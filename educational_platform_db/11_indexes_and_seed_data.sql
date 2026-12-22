-- Generated from educational_platform_schema_postgresql.sql
-- Run modules in filename order on a fresh PostgreSQL 15+ database.
BEGIN;
-- 12. Indexes for common access patterns
-- ---------------------------------------------------------------------------

CREATE INDEX idx_memberships_user ON tenant_memberships(user_id, status);
CREATE INDEX idx_students_tenant_name ON student_profiles(tenant_id, full_name);
CREATE INDEX idx_guardians_parent ON student_guardians(parent_id);
CREATE INDEX idx_groups_tenant_status ON teaching_groups(tenant_id, status);
CREATE INDEX idx_sessions_tenant_start ON teaching_sessions(tenant_id, starts_at);
CREATE INDEX idx_enrollments_student ON group_enrollments(student_id, status);
CREATE INDEX idx_bookings_tenant_status ON bookings(tenant_id, status, created_at DESC);
CREATE INDEX idx_attendance_student ON attendance_records(student_id, recorded_at DESC);
CREATE INDEX idx_resources_tenant_visibility ON learning_resources(tenant_id, visibility, status);
CREATE INDEX idx_assessments_group ON assessments(group_id, status);
CREATE INDEX idx_attempts_student ON assessment_attempts(student_id, submitted_at DESC);
CREATE INDEX idx_invoices_student_status ON invoices(student_id, status);
CREATE INDEX idx_payments_tenant_paid_at ON payments(tenant_id, paid_at DESC);
CREATE INDEX idx_notifications_user_status ON notifications(user_id, status, created_at DESC);
CREATE INDEX idx_messages_conversation_created ON messages(conversation_id, created_at);
CREATE INDEX idx_ai_jobs_tenant_status ON ai_generation_jobs(tenant_id, status, created_at DESC);
CREATE INDEX idx_audit_tenant_created ON audit_logs(tenant_id, created_at DESC);

-- Seed education systems (extend through admin UI/migrations)
INSERT INTO education_systems (code, name, country_code) VALUES
('EG_NATIONAL', 'Egyptian National', 'EG'),
('IG', 'IG', 'GB'),
('AMERICAN', 'American Diploma', 'US')
ON CONFLICT (code) DO NOTHING;

COMMIT;
