module Api
  module V1
    class ManagerController < ApplicationController
      before_action :authenticate_user!
      before_action :authorize_manager_or_above!
      wrap_parameters false

      # GET /api/v1/manager/dashboard
      def dashboard
        branch = current_user.branch
        return render json: { error: "No branch assigned" }, status: :unprocessable_entity unless branch

        today      = Date.today
        this_month = today.beginning_of_month..today.end_of_month

        render json: {
          branch:    branch.name,
          dashboard: {
            total_members:        User.customers.where("branch_id = ? OR preferred_branch_id = ?", branch.id, branch.id).count,
            active_plus_members:  branch_plus_members(branch),
            points_awarded_today: branch_points_today(branch, today),
            points_awarded_month: branch_points_month(branch, this_month),
            redemptions_today:    branch.redemptions.where(created_at: today.all_day).count,
            redemptions_month:    branch.redemptions.where(created_at: this_month).count,
            revenue_month:        branch_revenue_month(branch, this_month)
          }
        }, status: :ok
      end

      # GET /api/v1/manager/members
      def members
        branch    = current_user.branch
        customers = User.customers
                        .where("branch_id = ? OR preferred_branch_id = ?", branch.id, branch.id)
                        .includes(:membership)
                        .order(created_at: :desc)
        customers = customers.page(params[:page]).per(20)

        render json: {
          members:     customers.map { |c| member_payload(c) },
          total_count: customers.total_count,
          page:        customers.current_page,
          pages:       customers.total_pages
        }, status: :ok
      end

      # GET /api/v1/manager/transactions
      def transactions
        branch       = current_user.branch
        transactions = branch.points.includes(:user).recent.limit(50)

        render json: {
          transactions: transactions.map { |t| transaction_payload(t) }
        }, status: :ok
      end

      # GET /api/v1/manager/staff
      def staff_list
        branch = current_user.branch
        staff  = branch.users.where(role: [:staff, :branch_manager]).order(created_at: :desc)

        render json: {
          staff: staff.map { |s| staff_payload(s) }
        }, status: :ok
      end

      # POST /api/v1/manager/staff
      def create_staff
        branch = current_user.branch
        user   = User.new(create_staff_params)
        user.branch = branch
        user.role   = :staff

        if user.save
          log_audit(action: "staff_created", resource: "User", resource_id: user.id,
                    metadata: { name: user.full_name, branch: branch.name })
          render json: { message: "Staff created", staff: staff_payload(user) }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def create_staff_params
        params.permit(:first_name, :last_name, :email, :phone, :password)
      end

      def branch_plus_members(branch)
        User.customers
            .where("users.branch_id = ? OR users.preferred_branch_id = ?", branch.id, branch.id)
            .joins(:membership)
            .where(memberships: { tier: 1, status: 1 }).count
      end

      def branch_points_today(branch, today)
        branch.points.where(created_at: today.all_day, transaction_type: :earned).sum(:points)
      end

      def branch_points_month(branch, range)
        branch.points.where(created_at: range, transaction_type: :earned).sum(:points)
      end

      def branch_revenue_month(branch, range)
        branch.payments.where(created_at: range, status: :success).sum(:amount)
      end

      def member_payload(user)
        {
          id:            user.id,
          full_name:     user.full_name,
          member_number: user.member_number,
          phone:         user.phone,
          email:         user.email,
          tier:          user.membership&.tier || "rewards",
          status:        user.membership&.status || "none",
          total_points:  user.total_points,
          joined:        user.created_at.strftime("%d %b %Y")
        }
      end

      def transaction_payload(point)
        {
          id:               point.id,
          customer:         point.user&.full_name,
          member_number:    point.user&.member_number,
          points:           point.points,
          transaction_type: point.transaction_type,
          spend_amount:     point.spend_amount,
          description:      point.description,
          date:             point.created_at.strftime("%d %b %Y %H:%M")
        }
      end

      def staff_payload(user)
        {
          id:        user.id,
          full_name: user.full_name,
          email:     user.email,
          phone:     user.phone,
          role:      user.role,
          joined:    user.created_at.strftime("%d %b %Y")
        }
      end
    end
  end
end