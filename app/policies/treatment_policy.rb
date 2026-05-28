class TreatmentPolicy < ApplicationPolicy
  def show?
    AppointmentPolicy.new(user, record.appointment).show?
  end

  def create?
    user.admin? ||
      (user.vet? && user.vet.present? && record.appointment.vet_id == user.vet.id)
  end

  def update?
    create?
  end

  def destroy?
    create?
  end

  def permitted_attributes
    [:name, :medication, :dosage, :clinical_notes, :administered_at]
  end
end