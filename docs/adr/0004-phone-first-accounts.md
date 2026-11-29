# Phone-first accounts; Assistance is available to every user

Every citizen account is identified by a verified mobile number. There is no
anonymous case creation: an anonymous session may browse published information,
but a case, a 911 referral, or an LGU coordination request requires a phone
verified by OTP. The number is the callback channel for 911 and the LGU desk.

**Assistance is available to every phone-verified account.** We do not require a
PhilHealth account, a government ID, or an LGU verification review to see the
programme catalogue or apply. Those integrations are not realistic for a student
team, and they create a gate that does not match the product. A phone-verified
account sees information, coordination, and assistance.

Government ID review can return later as an optional trust badge, but it is not
an access gate. `citizen_verifications` and `account_tier` may remain for that
future use; the assistance policy checks `private.is_phone_verified()` only.

**Consequences:** `citizen_profiles` carries `phone_verified_at`; a case insert
trigger rejects unverified phones and fills `reporter_phone`;
`assistance_programmes` is readable by any phone-verified account and by LGU
staff. The LGU web manages the programme catalogue as information; it does not
gate access.
