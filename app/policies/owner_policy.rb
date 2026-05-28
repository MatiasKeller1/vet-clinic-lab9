class OwnerPolicy < ApplicationPolicy
  def index?
    user.admin? || user.vet?
  end

  def show?
    user.admin? || user.vet? || owns_record?
  end

  def create?
    user.admin?
  end

  def update?
    user.admin? || owns_record?
  end

  def destroy?
    user.admin?
  end

  def permitted_attributes
    [:first_name, :last_name, :email, :phone, :address]
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin? || user.vet?
        scope.all
      elsif user.owner?
        scope.where(user_id: user.id)
      else
        scope.none
      end
    end
  end

  private

  def owns_record?
    user.owner? && record.user_id == user.id
  end
end