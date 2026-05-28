class PetPolicy < ApplicationPolicy
  def index?
    true 
  end

  def show?
    user.admin? || user.vet? || owns_pet?
  end

  def create?
    user.admin? || user.owner?
  end

  def update?
    user.admin? || owns_pet?
  end

  def destroy?
    user.admin? || owns_pet?
  end
  def permitted_attributes
    base = [:name, :species, :breed, :date_of_birth, :weight, :photo]
    base += [:owner_id] if user.admin?
    base
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin? || user.vet?
        scope.all
      elsif user.owner? && user.owner.present?
        # Only the pets that belong to this user's Owner record.
        scope.where(owner_id: user.owner.id)
      else
        scope.none
      end
    end
  end

  private

  def owns_pet?
    user.owner? && user.owner.present? && record.owner_id == user.owner.id
  end
end