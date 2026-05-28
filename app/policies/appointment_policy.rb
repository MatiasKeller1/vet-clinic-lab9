class AppointmentPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    user.admin? || vets_appointment? || owners_appointment?
  end

  def create?
    user.admin? || user.vet? || user.owner?
  end

  def update?
    user.admin? || vets_appointment? || owners_appointment?
  end

  def destroy?
    user.admin? || vets_appointment? || owners_appointment?
  end

  def permitted_attributes
    base = [:date, :reason, :status]
    if user.admin?
      base += [:pet_id, :vet_id]
    elsif user.vet?
      base += [:pet_id]
    elsif user.owner?
      base += [:pet_id, :vet_id]
    end
    base
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.vet? && user.vet.present?
        scope.where(vet_id: user.vet.id)
      elsif user.owner? && user.owner.present?
        scope.joins(:pet).where(pets: { owner_id: user.owner.id })
      else
        scope.none
      end
    end
  end

  private

  def vets_appointment?
    user.vet? && user.vet.present? && record.vet_id == user.vet.id
  end

  def owners_appointment?
    user.owner? && user.owner.present? && record.pet.owner_id == user.owner.id
  end
end