-- The original account_balances migration omitted the timestamps that the
-- Prisma model expects, which makes every balance update fail at runtime.
ALTER TABLE "account_balances"
    ADD COLUMN IF NOT EXISTS "created_at" TIMESTAMP(0) DEFAULT now(),
    ADD COLUMN IF NOT EXISTS "updated_at" TIMESTAMP(0);
