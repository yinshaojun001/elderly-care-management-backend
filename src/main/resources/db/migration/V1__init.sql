CREATE TABLE users (
  id CHAR(36) NOT NULL,
  email VARCHAR(255) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  status ENUM('active','disabled') NOT NULL DEFAULT 'active',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  UNIQUE KEY uk_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE user_profiles (
  id CHAR(36) NOT NULL,
  role ENUM('admin','nurse','staff') NOT NULL DEFAULT 'staff',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  CONSTRAINT fk_user_profiles_users FOREIGN KEY (id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE staff (
  id CHAR(36) NOT NULL,
  name VARCHAR(100) NOT NULL,
  phone VARCHAR(20) NULL,
  position VARCHAR(50) NOT NULL,
  department VARCHAR(50) NULL,
  hire_date DATE NULL,
  status ENUM('active','inactive') NOT NULL DEFAULT 'active',
  user_id CHAR(36) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  KEY idx_staff_user_id (user_id),
  CONSTRAINT fk_staff_user FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE residents (
  id CHAR(36) NOT NULL,
  name VARCHAR(100) NOT NULL,
  id_number VARCHAR(18) NULL,
  birth_date DATE NULL,
  gender ENUM('male','female') NULL,
  phone VARCHAR(20) NULL,
  emergency_contact VARCHAR(100) NULL,
  emergency_phone VARCHAR(20) NULL,
  admission_date DATE NOT NULL,
  room_number VARCHAR(10) NULL,
  status ENUM('active','inactive') NOT NULL DEFAULT 'active',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE health_records (
  id CHAR(36) NOT NULL,
  resident_id CHAR(36) NOT NULL,
  medical_history TEXT NULL,
  allergies TEXT NULL,
  current_medications TEXT NULL,
  special_needs TEXT NULL,
  last_checkup DATE NULL,
  created_by CHAR(36) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  KEY idx_health_records_resident_id (resident_id),
  KEY idx_health_records_created_by (created_by),
  CONSTRAINT fk_health_records_resident FOREIGN KEY (resident_id) REFERENCES residents(id),
  CONSTRAINT fk_health_records_staff FOREIGN KEY (created_by) REFERENCES staff(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE schedules (
  id CHAR(36) NOT NULL,
  staff_id CHAR(36) NOT NULL,
  schedule_date DATE NOT NULL,
  shift_type ENUM('morning','afternoon','night') NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  area_assignment VARCHAR(100) NULL,
  status ENUM('scheduled','completed','cancelled') NOT NULL DEFAULT 'scheduled',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  KEY idx_schedules_staff_date (staff_id, schedule_date),
  CONSTRAINT fk_schedules_staff FOREIGN KEY (staff_id) REFERENCES staff(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE care_records (
  id CHAR(36) NOT NULL,
  resident_id CHAR(36) NOT NULL,
  staff_id CHAR(36) NOT NULL,
  care_type VARCHAR(50) NOT NULL,
  description TEXT NULL,
  care_time DATETIME(3) NOT NULL,
  status ENUM('completed','pending') NOT NULL DEFAULT 'completed',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  KEY idx_care_records_resident_id (resident_id),
  KEY idx_care_records_staff_id (staff_id),
  KEY idx_care_records_care_time (care_time),
  CONSTRAINT fk_care_records_resident FOREIGN KEY (resident_id) REFERENCES residents(id),
  CONSTRAINT fk_care_records_staff FOREIGN KEY (staff_id) REFERENCES staff(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE medication_plans (
  id CHAR(36) NOT NULL,
  resident_id CHAR(36) NOT NULL,
  medication_name VARCHAR(100) NOT NULL,
  dosage VARCHAR(50) NOT NULL,
  frequency VARCHAR(50) NOT NULL,
  schedule_times JSON NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NULL,
  status ENUM('active','inactive') NOT NULL DEFAULT 'active',
  created_by CHAR(36) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  KEY idx_medication_plans_resident_id (resident_id),
  KEY idx_medication_plans_created_by (created_by),
  CONSTRAINT fk_medication_plans_resident FOREIGN KEY (resident_id) REFERENCES residents(id),
  CONSTRAINT fk_medication_plans_staff FOREIGN KEY (created_by) REFERENCES staff(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE medication_records (
  id CHAR(36) NOT NULL,
  plan_id CHAR(36) NOT NULL,
  administered_by CHAR(36) NULL,
  administered_at DATETIME(3) NULL,
  status ENUM('administered','missed','refused') NOT NULL,
  notes TEXT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  KEY idx_medication_records_plan_id (plan_id),
  KEY idx_medication_records_administered_by (administered_by),
  KEY idx_medication_records_created_at (created_at),
  CONSTRAINT fk_medication_records_plan FOREIGN KEY (plan_id) REFERENCES medication_plans(id),
  CONSTRAINT fk_medication_records_staff FOREIGN KEY (administered_by) REFERENCES staff(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE visitor_records (
  id CHAR(36) NOT NULL,
  resident_id CHAR(36) NOT NULL,
  visitor_name VARCHAR(100) NOT NULL,
  visitor_phone VARCHAR(20) NULL,
  visitor_id_number VARCHAR(18) NULL,
  relationship VARCHAR(50) NULL,
  visit_start DATETIME(3) NOT NULL,
  visit_end DATETIME(3) NULL,
  purpose VARCHAR(200) NULL,
  registered_by CHAR(36) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  KEY idx_visitor_records_resident_id (resident_id),
  KEY idx_visitor_records_registered_by (registered_by),
  KEY idx_visitor_records_visit_start (visit_start),
  CONSTRAINT fk_visitor_records_resident FOREIGN KEY (resident_id) REFERENCES residents(id),
  CONSTRAINT fk_visitor_records_staff FOREIGN KEY (registered_by) REFERENCES staff(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
