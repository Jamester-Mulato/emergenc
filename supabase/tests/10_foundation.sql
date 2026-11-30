-- Foundation helpers.
do $$
begin
  perform tests.assert_true(
    to_regprocedure('private.set_updated_at()') is not null,
    'private.set_updated_at() exists'
  );
  perform tests.assert_true(
    to_regprocedure('private.normalize_name(text)') is not null,
    'private.normalize_name(text) exists'
  );
  perform tests.assert_eq(
    private.normalize_name('Cabadbaran District Hospital, Inc.'),
    'cabadbaran district',
    'normalize_name lowercases, strips punctuation and generic tokens'
  );
  perform tests.assert_eq(
    private.normalize_name('  City of Cabadbaran  Health   Center '),
    'cabadbaran health',
    'normalize_name removes city-of and collapses whitespace'
  );
end $$;
