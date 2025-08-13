# Database Setup Instructions

## Setting up the User Preferences Table

To enable the onboarding flow tracking, you need to create a `user_preferences` table in your Supabase database.

### Steps:

1. **Log in to your Supabase Dashboard**
   - Go to https://supabase.com/dashboard
   - Select your project

2. **Navigate to SQL Editor**
   - Click on "SQL Editor" in the left sidebar

3. **Run the Migration**
   - Copy the contents of `supabase_migration.sql`
   - Paste it into the SQL editor
   - Click "Run" to execute the migration

4. **Verify the Setup**
   - Go to "Table Editor" in the left sidebar
   - You should see a new table called `user_preferences`
   - The table should have the following columns:
     - `id` (UUID, Primary Key)
     - `user_id` (UUID, Foreign Key to auth.users)
     - `has_seen_onboarding` (Boolean)
     - `created_at` (Timestamp)
     - `updated_at` (Timestamp)

### What This Table Does:

- Tracks whether a user has completed the onboarding process
- Automatically creates a record when a user signs up
- Clears the onboarding status when a user logs out
- Uses Row Level Security (RLS) to ensure users can only access their own preferences

### Authentication Flow:

1. **First Time User:**
   - Shows splash screen → Onboarding → Sign Up/Login → Home Screen
   - Sets `has_seen_onboarding = true` after signup

2. **Returning User (Logged In):**
   - Shows splash screen → Home Screen directly

3. **After Logout:**
   - Resets to show onboarding again
   - User must go through: Onboarding → Login → Home Screen

### Troubleshooting:

If you encounter any issues:

1. **Permission Errors:**
   - Make sure RLS is enabled on the table
   - Check that the policies are correctly set up

2. **Table Not Found:**
   - Ensure the migration SQL has run successfully
   - Check for any error messages in the SQL editor

3. **Authentication Issues:**
   - Verify your Supabase URL and anon key in `main.dart`
   - Check that email authentication is enabled in your Supabase project settings 