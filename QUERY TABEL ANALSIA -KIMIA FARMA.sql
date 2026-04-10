-- Tabel analisa gabungan data transaksi, produk, dan cabang Kimia Farma
-- Tujuan: menghasilkan metrik bisnis seperti nett sales dan nett profit

CREATE OR REPLACE TABLE `rakamin-kf-analytics-492909.kimia_farma.tabel_analisa` AS
SELECT
    t.transaction_id,  -- ID transaksi
    t.date,            -- tanggal transaksi

    c.branch_id,       -- ID cabang
    c.branch_name,     -- nama cabang
    c.kota,            -- kota cabang
    c.provinsi,        -- provinsi cabang
    c.rating AS rating_cabang, -- rating cabang

    t.customer_name,   -- nama customer

    p.product_id,      -- ID produk
    p.product_name,    -- nama produk

    p.price AS actual_price, -- harga asli produk
    t.discount_percentage,    -- diskon (%)

    -- kategori persentase laba berdasarkan harga produk
    CASE 
        WHEN p.price <= 50000 THEN 0.10
        WHEN p.price <= 100000 THEN 0.15
        WHEN p.price <= 300000 THEN 0.20
        WHEN p.price <= 500000 THEN 0.25
        ELSE 0.30
    END AS persentase_gross_laba,

    -- pendapatan setelah diskon
    p.price - (p.price * t.discount_percentage / 100.0) AS nett_sales,

    -- keuntungan bersih
    (p.price - (p.price * t.discount_percentage / 100.0)) *
    CASE 
        WHEN p.price <= 50000 THEN 0.10
        WHEN p.price <= 100000 THEN 0.15
        WHEN p.price <= 300000 THEN 0.20
        WHEN p.price <= 500000 THEN 0.25
        ELSE 0.30
    END AS nett_profit,

    t.rating AS rating_transaksi -- rating transaksi dari customer

FROM `rakamin-kf-analytics-492909.kimia_farma.kf_final_transaction` t
JOIN `rakamin-kf-analytics-492909.kimia_farma.kf_product` p
    ON t.product_id = p.product_id
JOIN `rakamin-kf-analytics-492909.kimia_farma.kf_kantor_cabang` c
    ON t.branch_id = c.branch_id;