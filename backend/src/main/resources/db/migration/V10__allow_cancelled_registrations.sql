ALTER TABLE registrations DROP CONSTRAINT IF EXISTS chk_registrations_status;

ALTER TABLE registrations
    ADD CONSTRAINT chk_registrations_status
    CHECK (status IN ('pending', 'approved', 'rejected', 'cancelled'));
