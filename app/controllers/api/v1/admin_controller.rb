module Api
  module V1
    class AdminController < ApplicationController
      before_action :authenticate_user!
      before_action :authorize_super_admin!
      wrap_parameters false

      # GET /api/v1/admin/dashboard
      def dashboard
        today      = Date.today
        this_month = today.beginning_of_month..today.end_of_month

        render json: {
          dashboard: {
            total_customers:      User.customers.count,
            total_plus_members:   Membership.plus_members.count,
            founding_members:     Membership.founding_members.count,
            slots_remaining:      [200 - Membership.plus_members.count, 0].max,
            total_points_awarded: Point.earned.sum(:points),
            total_redemptions:    Redemption.approved.count,
            revenue_this_month:   Payment.successful.where(created_at: this_month).sum(:amount),
            revenue_all_time:     Payment.successful.sum(:amount),
            new_members_today:    User.customers.where(created_at: today.all_day).count,
            new_members_month:    User.customers.where(created_at: this_month).count,
            branches:             Branch.active.count
          }
        }, status: :ok
      end

      # GET /api/v1/admin/branches
      def branches
        branches = Branch.all.order(:name)
        render json: { branches: branches.map { |b| branch_payload(b) } }, status: :ok
      end

      # POST /api/v1/admin/branches
      def create_branch
        branch = Branch.new(branch_params)
        if branch.save
          log_audit(action: "branch_created", resource: "Branch", resource_id: branch.id,
                    metadata: { name: branch.name })
          render json: { message: "Branch created", branch: branch_payload(branch) }, status: :created
        else
          render json: { errors: branch.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/admin/branches/:id
      def update_branch
        branch = Branch.find(params[:id])
        if branch.update(branch_params)
          log_audit(action: "branch_updated", resource: "Branch", resource_id: branch.id)
          render json: { message: "Branch updated", branch: branch_payload(branch) }, status: :ok
        else
          render json: { errors: branch.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # GET /api/v1/admin/members
      def all_members
        members = User.customers.includes(:membership, :branch)
                      .order(created_at: :desc)
                      .page(params[:page]).per(25)

        render json: {
          members:     members.map { |m| member_payload(m) },
          total_count: members.total_count,
          page:        members.current_page,
          pages:       members.total_pages
        }, status: :ok
      end

      # GET /api/v1/admin/staff
      def all_staff
        staff = User.where(role: [:staff, :branch_manager])
                    .includes(:branch).order(created_at: :desc)

        render json: { staff: staff.map { |s| staff_payload(s) } }, status: :ok
      end

      # POST /api/v1/admin/staff
      def create_staff
        user = User.new(create_staff_params)
        if user.save
          log_audit(action: "staff_created", resource: "User", resource_id: user.id,
                    metadata: { name: user.full_name, role: user.role })
          render json: { message: "Staff created", staff: staff_payload(user) }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/admin/staff/:id
      def update_staff
        user = User.find(params[:id])
        if user.update(update_staff_params)
          log_audit(action: "staff_updated", resource: "User", resource_id: user.id)
          render json: { message: "Staff updated", staff: staff_payload(user) }, status: :ok
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # GET /api/v1/admin/rewards
      def rewards
        rewards = Reward.all.order(:points_required)
        render json: { rewards: rewards.map { |r| reward_payload(r) } }, status: :ok
      end

      # POST /api/v1/admin/rewards
      def create_reward
        reward = Reward.new(reward_params)
        if reward.save
          log_audit(action: "reward_created", resource: "Reward", resource_id: reward.id,
                    metadata: { name: reward.name })
          render json: { message: "Reward created", reward: reward_payload(reward) }, status: :created
        else
          render json: { errors: reward.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/admin/rewards/:id
      def update_reward
        reward = Reward.find(params[:id])
        if reward.update(reward_params)
          log_audit(action: "reward_updated", resource: "Reward", resource_id: reward.id)
          render json: { message: "Reward updated", reward: reward_payload(reward) }, status: :ok
        else
          render json: { errors: reward.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # GET /api/v1/admin/analytics
      def analytics
        branches = Branch.active.includes(:points, :redemptions)
        render json: {
          analytics: {
            by_branch:         branches.map { |b| branch_analytics(b) },
            top_customers:     top_customers_data,
            membership_growth: membership_growth_data
          }
        }, status: :ok
      end

      # GET /api/v1/admin/audit_logs
      def audit_logs
        logs = AuditLog.includes(:user, :branch)
                       .recent
                       .page(params[:page]).per(50)

        render json: {
          logs:        logs.map { |l| audit_log_payload(l) },
          total_count: logs.total_count,
          page:        logs.current_page,
          pages:       logs.total_pages
        }, status: :ok
      end

      private

      def branch_params
        params.permit(:name, :address, :phone, :is_active)
      end

      def create_staff_params
        params.permit(:first_name, :last_name, :email, :phone, :password, :role, :branch_id)
      end

      def update_staff_params
        params.permit(:first_name, :last_name, :email, :phone, :role, :branch_id, :is_active)
      end

      def reward_params
        params.permit(:name, :description, :points_required, :reward_type, :is_active, :stock_limit)
      end

      def branch_payload(branch)
        {
          id:            branch.id,
          name:          branch.name,
          address:       branch.address,
          phone:         branch.phone,
          is_active:     branch.is_active,
          total_members: User.customers.where("branch_id = ? OR preferred_branch_id = ?", branch.id, branch.id).count,
          created_at:    branch.created_at.strftime("%d %b %Y")
        }
      end

      def member_payload(user)
        {
          id:            user.id,
          full_name:     user.full_name,
          member_number: user.member_number,
          email:         user.email,
          phone:         user.phone,
          branch:        user.branch&.name,
          tier:          user.membership&.tier || "rewards",
          status:        user.membership&.status || "none",
          total_points:  user.total_points,
          joined:        user.created_at.strftime("%d %b %Y")
        }
      end

      def staff_payload(user)
        {
          id:        user.id,
          full_name: user.full_name,
          email:     user.email,
          phone:     user.phone,
          role:      user.role,
          branch:    user.branch&.name,
          is_active: user.is_active,
          joined:    user.created_at.strftime("%d %b %Y")
        }
      end

      def reward_payload(reward)
        {
          id:              reward.id,
          name:            reward.name,
          description:     reward.description,
          points_required: reward.points_required,
          reward_type:     reward.reward_type,
          is_active:       reward.is_active,
          stock_limit:     reward.stock_limit,
          total_redeemed:  reward.redemptions.approved.count
        }
      end

      def audit_log_payload(log)
        {
          id:          log.id,
          action:      log.action,
          resource:    log.resource,
          resource_id: log.resource_id,
          user:        log.user&.full_name,
          branch:      log.branch&.name,
          ip_address:  log.ip_address,
          date:        log.created_at.strftime("%d %b %Y %H:%M")
        }
      end

      def branch_analytics(branch)
        {
          branch:            branch.name,
          total_points:      branch.points.earned.sum(:points),
          total_redemptions: branch.redemptions.approved.count,
          total_members:     branch.users.customers.count
        }
      end

      def top_customers_data
        User.customers
            .joins(:points)
            .group("users.id")
            .order("SUM(points.points) DESC")
            .limit(10)
            .map do |u|
              {
                full_name:     u.full_name,
                member_number: u.member_number,
                total_points:  u.total_points
              }
            end
      end

      def membership_growth_data
        Membership.plus_members
                  .group("DATE(created_at)")
                  .count
                  .map { |date, count| { date: date, count: count } }
      end
    end
  end
end