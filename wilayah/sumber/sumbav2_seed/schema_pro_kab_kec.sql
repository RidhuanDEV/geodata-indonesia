CREATE TABLE lokasi_administratif_pro_kab_kec (
	id INTEGER PRIMARY KEY,
	kd_dagri TEXT,
	nama_dagri TEXT,
	kd_bps TEXT,
	nama_bps TEXT,
	type TEXT NOT NULL CHECK (type IN ('PRO','KAB','KEC')),
	status INTEGER NOT NULL,
	created_date TEXT,
	created_by TEXT,
	updated_date TEXT,
	updated_by TEXT,
	lat REAL,
	lng REAL
);

CREATE INDEX idx_lokasi_kd_dagri ON lokasi_administratif_pro_kab_kec (kd_dagri);
CREATE INDEX idx_lokasi_kd_bps ON lokasi_administratif_pro_kab_kec (kd_bps);
CREATE INDEX idx_lokasi_type ON lokasi_administratif_pro_kab_kec (type);
