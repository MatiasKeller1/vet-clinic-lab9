# VetClinic

Veterinary clinic management application built progressively across Labs 3–9 of ICC4103 / WebTech.

## Tech stack

- Ruby on Rails 8.1
- PostgreSQL
- Bootstrap 5.3
- Devise (authentication)
- Pundit (authorization)
- Active Storage (pet photos)
- Action Text (clinical notes)

## Setup

```bash
bundle install
bin/rails db:drop db:create db:migrate db:seed
bin/rails server
```

Visit http://localhost:3000

## Authorization (Lab 9)

The application enforces role-based authorization using Pundit. There are three roles, with the following responsibilities:

- **admin** — full CRUD on every resource (owners, pets, vets, appointments, treatments). Sees all records.
- **vet** — read-only on owners, pets, and other vets. Can edit their own vet profile. CRUD on appointments where they are the assigned vet, and on treatments under those appointments.
- **owner** — sees and edits only their own owner record. CRUD on their own pets and appointments (for their pets). Cannot create or modify treatments. Can list and view vets (to choose one when booking).

Public self sign-up was removed in this lab — every `User` must be linked via seeds or `bin/rails console` to either an `Owner` or a `Vet` record (admins are not linked to either).

### Seeded credentials

| Email                   | Password   | Role  | Linked record           |
|-------------------------|------------|-------|-------------------------|
| admin@vetclinic.test    | password   | admin | —                       |
| vet@vetclinic.test      | password   | vet   | Dr. Vincent Vetman      |
| owner@vetclinic.test    | password   | owner | Olivia Ownerson (Toby, Luna) |

### Notes for the TA

- The `role` field is not assignable from any user-facing form. Role changes happen only through seeds or the Rails console.
- Pundit's `verify_authorized` and `verify_policy_scoped` after-actions are enabled in `ApplicationController`. Any controller action that forgets to authorize will raise loudly.
- `Pundit::NotAuthorizedError` is rescued at the controller level and surfaced through the same flash partial used for Devise messages.
- "New", "Edit", and "Destroy" controls are hidden from users who are not authorized to use them, using Pundit's `policy()` view helper.
- The `owner_id` on pets and the `vet_id` / `pet_id` on appointments are protected via `permitted_attributes` in the corresponding policies — forging these values from the form will be silently dropped.