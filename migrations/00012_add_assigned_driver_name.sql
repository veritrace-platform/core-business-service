-- The assigned driver's name on the shipment (data-model.md §3.3). Like the participants' directory fields, it is a
-- snapshot taken when the driver is assigned (ADR-0002), so that every participant can see who carries the goods
-- without reading the carrier's users.

-- +goose Up
ALTER TABLE core.shipments ADD COLUMN assigned_driver_name text;

-- Filling in the name of drivers assigned before is not a change of the shipment, so updated_at keeps its value.
ALTER TABLE core.shipments DISABLE TRIGGER set_updated_at;
UPDATE core.shipments s
SET assigned_driver_name = u.full_name
FROM core.users u
WHERE u.id = s.assigned_driver_id;
ALTER TABLE core.shipments ENABLE TRIGGER set_updated_at;

ALTER TABLE core.shipments
    ADD CONSTRAINT shipments_assigned_driver_name_check
        CHECK ((assigned_driver_id IS NULL) = (assigned_driver_name IS NULL));

-- +goose Down
ALTER TABLE core.shipments DROP COLUMN assigned_driver_name;
