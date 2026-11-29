# Phone-first accounts with guest and verified tiers

Every citizen account is identified by a verified mobile number. There is no
anonymous case creation: an anonymous session may browse published information,
but a case, a 911 referral, or an LGU coordination request requires a phone
verified by OTP. The number is the callback channel for 911 and the LGU desk.

A **guest** is a phone-verified account without identity verification. A guest
sees information and coordination and can create a case, but **Assistance is
invisible** — no programme catalogue, no applications, no benefits entry points.
A government ID approved by an LGU verifier promotes the account to the verified
tier and unlocks Assistance.

**Consequences:** `citizen_profiles` carries `phone_verified_at` and
`account_tier`; a case insert trigger rejects unverified phones and fills
`reporter_phone`; `assistance_programmes` is readable only by
`private.is_verified_citizen()` or LGU staff; the client must never render an
assistance surface for a guest, even as an empty state.
