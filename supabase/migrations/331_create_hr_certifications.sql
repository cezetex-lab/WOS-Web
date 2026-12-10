-- Create missing hr_certifications table referenced by get_worker_certifications.
CREATE TABLE IF NOT EXISTS public.hr_certifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  nrp text NOT NULL,
  cert_name text,
  issuer text,
  issue_date date,
  expiry_date date,
  status text,
  created_at timestamptz NOT NULL DEFAULT now()
);