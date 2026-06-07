WITH invoice_payment_months AS (
    SELECT
        invoice.supplier_id,
        supplier.name AS supplier_name,
        invoice.invoice_ammount,
        invoice.due_date,
        date_diff('month', DATE '2026-06-30', invoice.due_date) AS payment_month_count
    FROM invoice
    JOIN supplier
        ON invoice.supplier_id = supplier.supplier_id
),
invoice_monthly_payments AS (
    SELECT
        supplier_id,
        supplier_name,
        invoice_ammount / payment_month_count AS payment_amount,
        last_day_of_month(date_add('month', month_offset, DATE '2026-06-01')) AS payment_date
    FROM invoice_payment_months
    CROSS JOIN UNNEST(sequence(0, payment_month_count - 1)) AS months(month_offset)
),
supplier_monthly_payments AS (
    SELECT
        supplier_id,
        supplier_name,
        payment_date,
        SUM(payment_amount) AS payment_amount
    FROM invoice_monthly_payments
    GROUP BY
        supplier_id,
        supplier_name,
        payment_date
),
supplier_totals AS (
    SELECT
        supplier_id,
        SUM(invoice_ammount) AS total_invoice_amount
    FROM invoice
    GROUP BY supplier_id
),
payment_plan AS (
    SELECT
        supplier_monthly_payments.supplier_id,
        supplier_monthly_payments.supplier_name,
        supplier_monthly_payments.payment_date,
        supplier_monthly_payments.payment_amount,
        supplier_totals.total_invoice_amount
    FROM supplier_monthly_payments
    JOIN supplier_totals
        ON supplier_monthly_payments.supplier_id = supplier_totals.supplier_id
)
SELECT
    supplier_id,
    supplier_name,
    CAST(payment_amount AS DECIMAL(8, 2)) AS payment_amount,
    CAST(
        total_invoice_amount
        - SUM(payment_amount) OVER (
            PARTITION BY supplier_id
            ORDER BY payment_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )
        AS DECIMAL(8, 2)
    ) AS balance_outstanding,
    payment_date
FROM payment_plan
ORDER BY
    supplier_id,
    payment_date;
    