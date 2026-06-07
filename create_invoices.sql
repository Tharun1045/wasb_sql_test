CREATE TABLE supplier (
    supplier_id TINYINT,
    name VARCHAR
);

CREATE TABLE invoice (
    supplier_id TINYINT,
    invoice_ammount DECIMAL(8, 2),
    due_date DATE
);

INSERT INTO supplier (
    supplier_id,
    name
)
VALUES
    (1, 'Catering Plus'),
    (2, 'Dave''s Discos'),
    (3, 'Entertainment tonight'),
    (4, 'Ice Ice Baby'),
    (5, 'Party Animals');

INSERT INTO invoice (
    supplier_id,
    invoice_ammount,
    due_date
)
VALUES
    (5, DECIMAL '6000.00', DATE '2026-09-30'),
    (1, DECIMAL '2000.00', DATE '2026-08-31'),
    (1, DECIMAL '1500.00', DATE '2026-09-30'),
    (2, DECIMAL '500.00', DATE '2026-07-31'),
    (3, DECIMAL '6000.00', DATE '2026-09-30'),
    (4, DECIMAL '4000.00', DATE '2026-12-31');
    