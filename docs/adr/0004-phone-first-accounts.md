# Phone-first accounts; Assistance is available to every user

Every citizen account is identified by a verified mobile number. There is no
anonymous citizen profile: an anonymous session may browse published facility
and assistance information, but saving, preferences, and any account-scoped
feature require a phone verified by OTP. The number is the citizen's contact
channel and login recovery path.

**Assistance is available to every phone-verified account.** We do not require a
PhilHealth account, a government ID, or an LGU verification review to see the
programme catalogue. Those integrations are not realistic for a student team,
and they create a gate that does not match the product. A phone-verified account
sees facilities, navigation, and assistance.

Government ID review can return later as an optional trust badge, but it is not
an access gate. `citizen_verifications` and `account_tier` may remain for that
future use; the assistance policy checks `private.is_phone_verified()` only.

**Consequences:** `citizen_profiles` carries `phone_verified_at`;
`assistance_programmes` is readable by any phone-verified account and by LGU
staff. The LGU web manages the programme catalogue as information; it does not
gate access. There is no case, referral, or coordination record that a phone
number unlocks.
