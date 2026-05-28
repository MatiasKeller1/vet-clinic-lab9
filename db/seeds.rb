PHOTO_DIR = Rails.root.join("db", "seeds", "pets")

def attach_photo(pet, filename)
  path = PHOTO_DIR.join(filename)
  unless File.exist?(path)
    puts "  ⚠ Skipping photo for #{pet.name} — file not found: #{filename}"
    return
  end

  ext = File.extname(filename).delete(".").downcase
  content_type = case ext
                 when "jpg", "jpeg" then "image/jpeg"
                 when "png"         then "image/png"
                 when "webp"        then "image/webp"
                 else
                   puts "  ⚠ Unknown extension for #{filename}, skipping"
                   return
                 end

  pet.photo.attach(io: File.open(path), filename: filename, content_type: content_type)
  puts "  ✓ Attached #{filename} to #{pet.name}"
end

puts "Clearing database..."
Treatment.destroy_all
Appointment.destroy_all
Pet.destroy_all
Vet.destroy_all
Owner.destroy_all
User.destroy_all

puts "Creating users..."

admin_user = User.create!(
  email:                 "admin@vetclinic.test",
  password:              "password",
  password_confirmation: "password",
  first_name:            "Adriana",
  last_name:             "Admin",
  role:                  :admin
)

vet_user = User.create!(
  email:                 "vet@vetclinic.test",
  password:              "password",
  password_confirmation: "password",
  first_name:            "Vincent",
  last_name:             "Vetman",
  role:                  :vet
)

owner_user = User.create!(
  email:                 "owner@vetclinic.test",
  password:              "password",
  password_confirmation: "password",
  first_name:            "Olivia",
  last_name:             "Ownerson",
  role:                  :owner
)

puts "  ✓ Created #{User.count} users"

puts "Creating owners..."

owner1 = Owner.create!(
  user: owner_user,
  first_name: "Olivia", last_name: "Ownerson",
  email: "owner@vetclinic.test",
  phone: "+56 9 1111 2222",
  address: "Av. Las Condes 1234, Las Condes, Santiago"
)

owner2 = Owner.create!(
  first_name: "Diego",   last_name: "Martínez",
  email: "diego.martinez@example.cl",
  phone: "+56 9 7654 3210",
  address: "Av. Apoquindo 5678, Las Condes, Santiago"
)

owner3 = Owner.create!(
  first_name: "Valentina", last_name: "Soto",
  email: "valentina.soto@example.cl",
  phone: "+56 9 9876 5432",
  address: "Av. Vitacura 9012, Vitacura, Santiago"
)

puts "Creating pets..."

pet1 = owner1.pets.create!(
  name: "Toby", species: "dog", breed: "Golden Retriever",
  date_of_birth: Date.new(2020, 5, 14), weight: 28.5
)
attach_photo(pet1, "toby.jpg")

pet2 = owner1.pets.create!(
  name: "Luna", species: "cat", breed: "Siamese",
  date_of_birth: Date.new(2021, 9, 3), weight: 4.2
)
attach_photo(pet2, "luna.jpg")

pet3 = owner2.pets.create!(
  name: "Rocky", species: "dog", breed: "French Bulldog",
  date_of_birth: Date.new(2019, 2, 22), weight: 12.8
)
attach_photo(pet3, "rocky.jpg")

pet4 = owner2.pets.create!(
  name: "Coco", species: "rabbit", breed: "Holland Lop",
  date_of_birth: Date.new(2022, 7, 10), weight: 1.6
)
attach_photo(pet4, "coco.jpg")

pet5 = owner3.pets.create!(
  name: "Mishi", species: "cat", breed: "Persian",
  date_of_birth: Date.new(2018, 11, 30), weight: 5.1
)
attach_photo(pet5, "mishi.jpg")

puts "Creating vets..."

vet1 = Vet.create!(
  user: vet_user,
  first_name: "Vincent", last_name: "Vetman",
  email: "vet@vetclinic.test",
  phone: "+56 2 2111 1111",
  specialization: "General Practice"
)

vet2 = Vet.create!(
  first_name: "Francisca", last_name: "Pérez",
  email: "francisca.perez@vetclinic.cl",
  phone: "+56 2 2987 6543",
  specialization: "Surgery"
)

vet3 = Vet.create!(
  first_name: "Matías", last_name: "Gallardo",
  email: "matias.gallardo@vetclinic.cl",
  phone: "+56 2 2456 7890",
  specialization: "Dermatology"
)

puts "Creating appointments..."

appt1 = Appointment.create!(
  pet: pet1, vet: vet1,
  date: 1.month.ago.change(hour: 10, min: 0),
  reason: "Annual vaccination and general check-up",
  status: :completed
)

appt2 = Appointment.create!(
  pet: pet3, vet: vet2,
  date: 3.weeks.ago.change(hour: 9, min: 30),
  reason: "Surgical removal of a foreign object",
  status: :completed
)

appt3 = Appointment.create!(
  pet: pet5, vet: vet3,
  date: 2.weeks.ago.change(hour: 11, min: 0),
  reason: "Recurrent dermatitis and hair loss",
  status: :completed
)

appt4 = Appointment.create!(
  pet: pet4, vet: vet1,
  date: 5.days.ago.change(hour: 12, min: 0),
  reason: "General check-up",
  status: :cancelled
)

appt5 = Appointment.create!(
  pet: pet2, vet: vet1,
  date: 3.days.from_now.change(hour: 16, min: 30),
  reason: "Weight control and deworming",
  status: :scheduled
)

appt6 = Appointment.create!(
  pet: pet1, vet: vet1,
  date: 1.week.from_now.change(hour: 10, min: 30),
  reason: "Post-vaccination check-up",
  status: :scheduled
)

appt7 = Appointment.create!(
  pet: pet3, vet: vet2,
  date: Time.current.change(hour: 14, min: 0),
  reason: "Follow-up after surgery",
  status: :in_progress
)

puts "Creating treatments..."

appt1.treatments.create!(
  name: "Hexavalent canine vaccine",
  medication: "Nobivac DHPPi+L",
  dosage: "1 ml subcutaneous",
  administered_at: appt1.date + 15.minutes,
  clinical_notes: <<~HTML
    <h2>Vaccination notes</h2>
    <p>Vaccine applied <strong>without adverse reactions</strong>. Patient remained calm throughout the procedure.</p>
    <ul>
      <li>Next booster scheduled in <strong>12 months</strong></li>
      <li>Owner advised about possible mild lethargy in next 24 hours</li>
      <li>Hydration and rest recommended</li>
    </ul>
  HTML
)

appt1.treatments.create!(
  name: "Internal antiparasitic",
  medication: "Drontal Plus",
  dosage: "1 tablet per 10 kg",
  administered_at: appt1.date + 25.minutes,
  clinical_notes: <<~HTML
    <h2>Deworming protocol</h2>
    <p>Administered orally with food. Owner was given a written reminder for the next dose.</p>
    <ul>
      <li>Repeat in <strong>3 months</strong></li>
      <li>Combine with regular external antiparasitic if needed</li>
    </ul>
  HTML
)

appt2.treatments.create!(
  name: "General anesthesia",
  medication: "Propofol + Isoflurane",
  dosage: "4 mg/kg induction",
  administered_at: appt2.date + 15.minutes,
  clinical_notes: <<~HTML
    <h2>Anesthesia</h2>
    <p>Induction smooth. <strong>Vitals stable</strong> throughout the surgery:</p>
    <ul>
      <li>Heart rate: 95–105 bpm</li>
      <li>SpO₂: 98–100%</li>
      <li>Temperature maintained at 37.8 °C</li>
    </ul>
    <p>Recovery uneventful. Patient awake and responsive within 20 minutes.</p>
  HTML
)

appt2.treatments.create!(
  name: "Post-op antibiotic",
  medication: "Amoxicillin + Clavulanic acid",
  dosage: "12.5 mg/kg every 12h for 7 days",
  administered_at: appt2.date + 2.hours,
  clinical_notes: <<~HTML
    <h2>Post-operative care</h2>
    <p>Treatment to begin the day after surgery.</p>
    <ul>
      <li>Schedule follow-up in <strong>10 days</strong> for stitch removal</li>
      <li>Watch for signs of infection: redness, swelling, discharge</li>
      <li>Restrict physical activity for at least 7 days</li>
    </ul>
  HTML
)

appt3.treatments.create!(
  name: "Topical antifungal treatment",
  medication: "Ketoconazole shampoo 2%",
  dosage: "Apply 2 times per week",
  administered_at: appt3.date + 20.minutes,
  clinical_notes: <<~HTML
    <h2>Dermatology protocol</h2>
    <p>Apply shampoo, leave on for <strong>10 minutes</strong>, then rinse thoroughly.</p>
    <ul>
      <li>Use lukewarm water</li>
      <li>Avoid contact with eyes</li>
      <li>Reassess skin condition in 3 weeks</li>
    </ul>
  HTML
)

appt7.treatments.create!(
  name: "Post-surgery wound inspection",
  medication: "Chlorhexidine solution",
  dosage: "Topical, once daily",
  administered_at: appt7.date + 10.minutes,
  clinical_notes: <<~HTML
    <h2>Wound assessment</h2>
    <p>Wound is healing well. No signs of infection.</p>
    <ul>
      <li>Continue daily cleaning until next visit</li>
      <li>Stitches scheduled for removal next week</li>
    </ul>
  HTML
)

puts ""
puts "============================================"
puts "Seed completed successfully:"
puts "  Users:              #{User.count}"
puts "    admins:           #{User.admin.count}"
puts "    vets:             #{User.vet.count}"
puts "    owners:           #{User.owner.count}"
puts "  Owners:             #{Owner.count}"
puts "    linked to user:   #{Owner.where.not(user_id: nil).count}"
puts "  Pets:               #{Pet.count}"
puts "    with photo:       #{Pet.joins(:photo_attachment).count}"
puts "  Vets:               #{Vet.count}"
puts "    linked to user:   #{Vet.where.not(user_id: nil).count}"
puts "  Appointments:       #{Appointment.count}"
puts "    upcoming:         #{Appointment.upcoming.count}"
puts "    past:             #{Appointment.past.count}"
puts "    Vincent's:        #{vet1.appointments.count}"
puts "  Treatments:         #{Treatment.count}"
puts "============================================"