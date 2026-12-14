# Supabase Beginner Setup Guide for SeeYourTask

Welcome to Supabase! Supabase is an open-source Firebase alternative powered by PostgreSQL. This guide provides step-by-step instructions for setting up your database, authentication, and security rules.

---

## 1. Create Your Free Supabase Project

1. Go to [https://supabase.com](https://supabase.com) and click **Start your project**.
2. Sign in with your GitHub account.
3. On your dashboard, click **New Project**.
4. Configure your project:
   - **Name:** `SeeYourTask` (or your preferred project name).
   - **Database Password:** Enter a strong password and save it somewhere safe.
   - **Region:** Choose a region close to your location (e.g., `Singapore (ap-southeast-1)` or `Southeast Asia`).
   - **Pricing Plan:** Select the **Free Tier**.
5. Click **Create new project** and wait ~1-2 minutes for PostgreSQL to provision.

---

## 2. Obtain Your API Keys

To connect your Flutter application to Supabase, you need two credentials:

1. In your Supabase project dashboard, click the **Settings (gear icon)** at the bottom of the left sidebar.
2. Select **API** under the Configuration section.
3. Copy the following two values:
   - **Project URL:** e.g., `https://xyzcompany.supabase.co`
   - **anon / public key:** A long JWT token starting with `eyJhbGci...`

> ⚠️ **IMPORTANT SECURITY NOTICE:**
> - **NEVER** use or share the `service_role` (secret) key in Flutter code! The `service_role` key bypasses all Row Level Security.
> - Only use the **anon / public** key inside your Flutter app.

---

## 3. Execute the Database Schema & RLS Policies

Supabase has an integrated web-based SQL query editor.

1. On the left sidebar of your Supabase dashboard, click the **SQL Editor** icon (represented by `>_`).
2. Click **New query** (or the **+** button).
3. Paste the entire SQL script below into the query editor:

```sql
-- ============================================================================
-- SEEYOURTASK DATABASE SCHEMA & ROW LEVEL SECURITY SETUP
-- ============================================================================

-- 1. PROFILES TABLE (Synced with Supabase Auth)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    display_name TEXT NOT NULL,
    avatar_url TEXT,
    role_title TEXT DEFAULT 'Software Engineer',
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Trigger: Automatically create a profile record when a new user signs up in Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, display_name, avatar_url)
    VALUES (
        new.id,
        new.email,
        COALESCE(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1)),
        new.raw_user_meta_data->>'avatar_url'
    )
    ON CONFLICT (id) DO NOTHING;
    RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- 2. BOARDS (Workspaces / Projects)
CREATE TABLE IF NOT EXISTS public.boards (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    project_key TEXT NOT NULL, -- e.g. 'SYT', 'CORE'
    created_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 3. BOARD MEMBERS (Team Members & Project Roles)
CREATE TABLE IF NOT EXISTS public.board_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    board_id UUID NOT NULL REFERENCES public.boards(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    role TEXT NOT NULL CHECK (role IN ('owner', 'lead', 'developer', 'client', 'viewer')),
    joined_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE (board_id, user_id)
);

-- 4. LISTS (Kanban Columns / Workflow Stages)
CREATE TABLE IF NOT EXISTS public.lists (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    board_id UUID NOT NULL REFERENCES public.boards(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    position INTEGER NOT NULL DEFAULT 0,
    is_done_stage BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 5. CARDS (Tasks / Issues)
CREATE TABLE IF NOT EXISTS public.cards (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    board_id UUID NOT NULL REFERENCES public.boards(id) ON DELETE CASCADE,
    list_id UUID NOT NULL REFERENCES public.lists(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    issue_type TEXT NOT NULL DEFAULT 'task' CHECK (issue_type IN ('task', 'bug', 'story', 'epic')),
    priority TEXT NOT NULL DEFAULT 'medium' CHECK (priority IN ('lowest', 'low', 'medium', 'high', 'urgent')),
    assigned_to UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    reporter_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    position INTEGER NOT NULL DEFAULT 0,
    story_points SMALLINT,
    start_date TIMESTAMPTZ,
    due_date TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 6. CARD CHECKLISTS (Subtasks)
CREATE TABLE IF NOT EXISTS public.card_checklists (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    card_id UUID NOT NULL REFERENCES public.cards(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    is_completed BOOLEAN NOT NULL DEFAULT false,
    position INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 7. CARD COMMENTS
CREATE TABLE IF NOT EXISTS public.card_comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    card_id UUID NOT NULL REFERENCES public.cards(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.boards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.board_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lists ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.card_checklists ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.card_comments ENABLE ROW LEVEL SECURITY;

-- Helper Function: Check if authenticated user is member of a board
CREATE OR REPLACE FUNCTION public.is_board_member(lookup_board_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.board_members
        WHERE board_id = lookup_board_id AND user_id = auth.uid()
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Profiles: Authenticated users can view profiles; users can update only their own
DROP POLICY IF EXISTS "Profiles viewable by authenticated users" ON public.profiles;
CREATE POLICY "Profiles viewable by authenticated users" 
    ON public.profiles FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile" 
    ON public.profiles FOR UPDATE TO authenticated USING (auth.uid() = id);

-- Boards: Board creator can insert; members can view/update
DROP POLICY IF EXISTS "Members can view boards" ON public.boards;
CREATE POLICY "Members can view boards" 
    ON public.boards FOR SELECT TO authenticated 
    USING (created_by = auth.uid() OR public.is_board_member(id));

DROP POLICY IF EXISTS "Users can create boards" ON public.boards;
CREATE POLICY "Users can create boards" 
    ON public.boards FOR INSERT TO authenticated 
    WITH CHECK (auth.uid() = created_by);

DROP POLICY IF EXISTS "Board owners and leads can update boards" ON public.boards;
CREATE POLICY "Board owners and leads can update boards" 
    ON public.boards FOR UPDATE TO authenticated 
    USING (created_by = auth.uid() OR EXISTS (
        SELECT 1 FROM public.board_members 
        WHERE board_id = id AND user_id = auth.uid() AND role IN ('owner', 'lead')
    ));

-- Board Members: Visible if member of the board; insert allowed by creator/lead
DROP POLICY IF EXISTS "Members can view board membership" ON public.board_members;
CREATE POLICY "Members can view board membership" 
    ON public.board_members FOR SELECT TO authenticated 
    USING (public.is_board_member(board_id) OR user_id = auth.uid());

DROP POLICY IF EXISTS "Owners can add members" ON public.board_members;
CREATE POLICY "Owners can add members" 
    ON public.board_members FOR INSERT TO authenticated 
    WITH CHECK (EXISTS (
        SELECT 1 FROM public.boards WHERE id = board_id AND created_by = auth.uid()
    ) OR user_id = auth.uid());

-- Lists: Accessible only to members of the parent board
DROP POLICY IF EXISTS "Members view lists" ON public.lists;
CREATE POLICY "Members view lists" 
    ON public.lists FOR SELECT TO authenticated 
    USING (public.is_board_member(board_id));

DROP POLICY IF EXISTS "Members mutate lists" ON public.lists;
CREATE POLICY "Members mutate lists" 
    ON public.lists FOR ALL TO authenticated 
    USING (public.is_board_member(board_id));

-- Cards: Accessible only to members of the parent board
DROP POLICY IF EXISTS "Members view cards" ON public.cards;
CREATE POLICY "Members view cards" 
    ON public.cards FOR SELECT TO authenticated 
    USING (public.is_board_member(board_id));

DROP POLICY IF EXISTS "Members mutate cards" ON public.cards;
CREATE POLICY "Members mutate cards" 
    ON public.cards FOR ALL TO authenticated 
    USING (public.is_board_member(board_id));

-- Checklists & Comments: Linked to cards
DROP POLICY IF EXISTS "Members view checklists" ON public.card_checklists;
CREATE POLICY "Members view checklists" 
    ON public.card_checklists FOR SELECT TO authenticated 
    USING (EXISTS (
        SELECT 1 FROM public.cards c 
        WHERE c.id = card_id AND public.is_board_member(c.board_id)
    ));

DROP POLICY IF EXISTS "Members mutate checklists" ON public.card_checklists;
CREATE POLICY "Members mutate checklists" 
    ON public.card_checklists FOR ALL TO authenticated 
    USING (EXISTS (
        SELECT 1 FROM public.cards c 
        WHERE c.id = card_id AND public.is_board_member(c.board_id)
    ));

DROP POLICY IF EXISTS "Members view comments" ON public.card_comments;
CREATE POLICY "Members view comments" 
    ON public.card_comments FOR SELECT TO authenticated 
    USING (EXISTS (
        SELECT 1 FROM public.cards c 
        WHERE c.id = card_id AND public.is_board_member(c.board_id)
    ));

DROP POLICY IF EXISTS "Members insert comments" ON public.card_comments;
CREATE POLICY "Members insert comments" 
    ON public.card_comments FOR INSERT TO authenticated 
    WITH CHECK (auth.uid() = user_id AND EXISTS (
        SELECT 1 FROM public.cards c 
        WHERE c.id = card_id AND public.is_board_member(c.board_id)
    ));
```

4. Click the green **Run** button at the bottom right.
5. You should see `Success. No rows returned`. All 7 tables and security rules are now active!

---

## 4. Enabling Authentication Providers

1. In Supabase, navigate to **Authentication** (person icon) -> **Providers**.
2. **Email** is enabled by default.
3. For easier testing in local development without waiting for real verification emails:
   - Click **Email** to expand settings.
   - Toggle **Confirm email** to **OFF** (Disabled).
   - Click **Save**.
   *(This lets you register accounts and log in immediately without email confirmation).*

---

## 5. Connecting with Flutter

In your Flutter app (`lib/core/constants/supabase_constants.dart`), place your credentials:

```dart
class SupabaseConstants {
  static const String supabaseUrl = 'YOUR_SUPABASE_PROJECT_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
}
```

The app is built with a mock fallback mode: if the credentials are left as placeholders, the app automatically switches to rich offline sample data so you can develop and test the UI without connection errors. When you're ready, simply paste your real URL and Anon key to connect to live Supabase!

---

## 6. Migration: Collaboration & Audit Trail System (Run This Next in SQL Editor)

To enable the new team collaboration features, Option D fields (Handled By, Spotted By, Verified By, Watched By), project quick-join codes, and the tamper-proof audit trail, run this SQL script in your Supabase **SQL Editor**:

```sql
-- ============================================================================
-- COLLABORATION & AUDIT TRAIL MIGRATION SCRIPT
-- ============================================================================

-- 1. Add Project Quick-Join Code to Boards
ALTER TABLE public.boards 
ADD COLUMN IF NOT EXISTS invite_code TEXT UNIQUE DEFAULT upper(substring(md5(random()::text) from 1 for 8));

UPDATE public.boards 
SET invite_code = upper(substring(md5(random()::text) from 1 for 8))
WHERE invite_code IS NULL;

-- 2. Create Board Invitations Table (For Email Invites)
CREATE TABLE IF NOT EXISTS public.board_invitations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    board_id UUID NOT NULL REFERENCES public.boards(id) ON DELETE CASCADE,
    inviter_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    invitee_email TEXT NOT NULL,
    invite_code TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'developer' CHECK (role IN ('owner', 'lead', 'developer', 'client', 'viewer')),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'revoked', 'expired')),
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    expires_at TIMESTAMPTZ DEFAULT (now() + interval '7 days')
);

ALTER TABLE public.board_invitations ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Members can view invitations" ON public.board_invitations;
CREATE POLICY "Members can view invitations"
    ON public.board_invitations FOR SELECT TO authenticated
    USING (public.is_board_member(board_id) OR invitee_email = auth.jwt()->>'email');

DROP POLICY IF EXISTS "Owners and leads can create invitations" ON public.board_invitations;
CREATE POLICY "Owners and leads can create invitations"
    ON public.board_invitations FOR INSERT TO authenticated
    WITH CHECK (auth.uid() = inviter_id AND (
        EXISTS (
            SELECT 1 FROM public.board_members 
            WHERE board_id = board_invitations.board_id 
              AND user_id = auth.uid() 
              AND role IN ('owner', 'lead')
        ) OR EXISTS (
            SELECT 1 FROM public.boards 
            WHERE id = board_invitations.board_id 
              AND created_by = auth.uid()
        )
    ));

-- 3. Add Option D Multi-Collaborator Fields to Cards Table
ALTER TABLE public.cards
ADD COLUMN IF NOT EXISTS handled_by UUID[] DEFAULT '{}',
ADD COLUMN IF NOT EXISTS spotted_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
ADD COLUMN IF NOT EXISTS verified_by UUID[] DEFAULT '{}',
ADD COLUMN IF NOT EXISTS watched_by UUID[] DEFAULT '{}';

-- 4. Create Task Activities Table (Append-Only Tamper-Proof Audit Trail)
CREATE TABLE IF NOT EXISTS public.task_activities (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    card_id UUID NOT NULL REFERENCES public.cards(id) ON DELETE CASCADE,
    board_id UUID NOT NULL REFERENCES public.boards(id) ON DELETE CASCADE,
    actor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    action_type TEXT NOT NULL,
    description TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.task_activities ENABLE ROW LEVEL SECURITY;

-- Board members can inspect audit trail
DROP POLICY IF EXISTS "Board members can view audit trail" ON public.task_activities;
CREATE POLICY "Board members can view audit trail"
    ON public.task_activities FOR SELECT TO authenticated
    USING (public.is_board_member(board_id));

-- Actors can insert their own actions
DROP POLICY IF EXISTS "Actors can insert audit records" ON public.task_activities;
CREATE POLICY "Actors can insert audit records"
    ON public.task_activities FOR INSERT TO authenticated
    WITH CHECK (auth.uid() = actor_id AND public.is_board_member(board_id));

-- Prevent tampering (Append-only enforcement)
DROP POLICY IF EXISTS "No updates on audit trail" ON public.task_activities;
CREATE POLICY "No updates on audit trail"
    ON public.task_activities FOR UPDATE TO authenticated USING (false);

DROP POLICY IF EXISTS "No deletes on audit trail" ON public.task_activities;
CREATE POLICY "No deletes on audit trail"
    ON public.task_activities FOR DELETE TO authenticated USING (false);
```

---

## 7. Project Settings, Member Management & Quick-Join RPC Function (New)

Run the SQL script below in the **Supabase SQL Editor** to enable instant invite-code joining (bypassing RLS safely), project governance rules, and member role management:

```sql
-- ============================================================================
-- 1. ADD GOVERNANCE RULES COLUMN TO BOARDS
-- ============================================================================
ALTER TABLE public.boards 
ADD COLUMN IF NOT EXISTS rules JSONB DEFAULT '{"only_admin_can_create_tasks": false, "only_admin_can_delete_tasks": true, "only_handled_by_can_move_tasks": false, "require_verification_to_complete": false}'::jsonb;

-- Ensure invite_code column exists and is populated
ALTER TABLE public.boards 
ADD COLUMN IF NOT EXISTS invite_code TEXT;

UPDATE public.boards 
SET invite_code = 'SYT-' || upper(substring(md5(random()::text) from 1 for 6))
WHERE invite_code IS NULL;

-- ============================================================================
-- 2. UPDATE BOARD MEMBERS ROLES & POLICIES
-- ============================================================================
-- Update check constraint on role to allow reporter, watcher, and co-admin
ALTER TABLE public.board_members DROP CONSTRAINT IF EXISTS board_members_role_check;
ALTER TABLE public.board_members 
ADD CONSTRAINT board_members_role_check 
CHECK (role IN ('owner', 'lead', 'developer', 'client', 'viewer', 'reporter', 'watcher', 'co-admin'));

-- Allow Owners and Leads to update member roles
DROP POLICY IF EXISTS "Owners and leads can update member roles" ON public.board_members;
CREATE POLICY "Owners and leads can update member roles" 
    ON public.board_members FOR UPDATE TO authenticated 
    USING (EXISTS (
        SELECT 1 FROM public.boards WHERE id = board_id AND created_by = auth.uid()
    ) OR EXISTS (
        SELECT 1 FROM public.board_members bm WHERE bm.board_id = board_members.board_id AND bm.user_id = auth.uid() AND bm.role IN ('owner', 'lead')
    ));

-- Allow Owners and Leads to remove members, or members to leave
DROP POLICY IF EXISTS "Owners, leads can remove members or user can leave" ON public.board_members;
CREATE POLICY "Owners, leads can remove members or user can leave" 
    ON public.board_members FOR DELETE TO authenticated 
    USING (user_id = auth.uid() OR EXISTS (
        SELECT 1 FROM public.boards WHERE id = board_id AND created_by = auth.uid()
    ) OR EXISTS (
        SELECT 1 FROM public.board_members bm WHERE bm.board_id = board_members.board_id AND bm.user_id = auth.uid() AND bm.role IN ('owner', 'lead')
    ));

-- Allow Board deletion by owner
DROP POLICY IF EXISTS "Owners can delete boards" ON public.boards;
CREATE POLICY "Owners can delete boards"
    ON public.boards FOR DELETE TO authenticated
    USING (created_by = auth.uid());

-- Drop any broad lookup policies to ensure strict workspace isolation
DROP POLICY IF EXISTS "Anyone authenticated can lookup by invite code" ON public.boards;

-- Re-enforce strict board isolation: Users can ONLY see boards they own or are members of
DROP POLICY IF EXISTS "Members can view boards" ON public.boards;
CREATE POLICY "Members can view boards" 
    ON public.boards FOR SELECT TO authenticated 
    USING (created_by = auth.uid() OR public.is_board_member(id));

-- ============================================================================
-- 3. BOARD JOIN REQUESTS (Manual Owner Approval for Security)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.board_join_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    board_id UUID NOT NULL REFERENCES public.boards(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    requested_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    reviewed_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    reviewed_at TIMESTAMPTZ,
    UNIQUE (board_id, user_id)
);

ALTER TABLE public.board_join_requests ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users view own join requests" ON public.board_join_requests;
CREATE POLICY "Users view own join requests"
    ON public.board_join_requests FOR SELECT TO authenticated
    USING (user_id = auth.uid());

DROP POLICY IF EXISTS "Owners and leads view join requests" ON public.board_join_requests;
CREATE POLICY "Owners and leads view join requests"
    ON public.board_join_requests FOR SELECT TO authenticated
    USING (EXISTS (
        SELECT 1 FROM public.boards WHERE id = board_id AND created_by = auth.uid()
    ) OR EXISTS (
        SELECT 1 FROM public.board_members bm WHERE bm.board_id = board_join_requests.board_id AND bm.user_id = auth.uid() AND bm.role IN ('owner', 'lead')
    ));

DROP POLICY IF EXISTS "Users can create join request" ON public.board_join_requests;
CREATE POLICY "Users can create join request"
    ON public.board_join_requests FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid());

DROP POLICY IF EXISTS "Owners and leads review join requests" ON public.board_join_requests;
CREATE POLICY "Owners and leads review join requests"
    ON public.board_join_requests FOR UPDATE TO authenticated
    USING (EXISTS (
        SELECT 1 FROM public.boards WHERE id = board_id AND created_by = auth.uid()
    ) OR EXISTS (
        SELECT 1 FROM public.board_members bm WHERE bm.board_id = board_join_requests.board_id AND bm.user_id = auth.uid() AND bm.role IN ('owner', 'lead')
    ));

-- ============================================================================
-- 4. ATOMIC FUNCTION: SUBMIT JOIN REQUEST VIA INVITE CODE
-- ============================================================================
CREATE OR REPLACE FUNCTION public.join_board_by_invite_code(code_input text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    target_board record;
    user_id_val uuid;
    existing_member record;
    existing_request record;
    found_board_id uuid;
    target_role text := 'developer';
BEGIN
    user_id_val := auth.uid();
    IF user_id_val IS NULL THEN
        RETURN jsonb_build_object('success', false, 'message', 'User not authenticated.');
    END IF;

    -- 1. Try to find board by direct invite_code (case-insensitive)
    SELECT * INTO target_board FROM public.boards 
    WHERE UPPER(invite_code) = UPPER(TRIM(code_input)) 
    LIMIT 1;

    IF target_board.id IS NOT NULL THEN
        found_board_id := target_board.id;
    ELSE
        -- 2. Try to find pending invitation by invite_code
        SELECT board_id, role INTO found_board_id, target_role FROM public.board_invitations
        WHERE UPPER(invite_code) = UPPER(TRIM(code_input)) AND status = 'pending'
        LIMIT 1;
    END IF;

    IF found_board_id IS NULL THEN
        RETURN jsonb_build_object('success', false, 'message', 'Invalid or expired invite code.');
    END IF;

    -- 3. Check if already an active member
    SELECT * INTO existing_member FROM public.board_members 
    WHERE board_id = found_board_id AND user_id = user_id_val;

    IF existing_member.id IS NOT NULL THEN
        RETURN jsonb_build_object(
            'success', true,
            'status', 'already_member',
            'board_id', found_board_id,
            'message', 'You are already a member of this workspace.'
        );
    END IF;

    -- 4. Check if join request is already pending or was rejected
    SELECT * INTO existing_request FROM public.board_join_requests 
    WHERE board_id = found_board_id AND user_id = user_id_val;

    IF existing_request.id IS NOT NULL THEN
        IF existing_request.status = 'pending' THEN
            RETURN jsonb_build_object(
                'success', true,
                'status', 'pending_approval',
                'board_id', found_board_id,
                'message', 'Join request already submitted. Awaiting project owner confirmation.'
            );
        ELSIF existing_request.status = 'rejected' THEN
            UPDATE public.board_join_requests 
            SET status = 'pending', requested_at = now(), reviewed_by = NULL, reviewed_at = NULL
            WHERE id = existing_request.id;

            RETURN jsonb_build_object(
                'success', true,
                'status', 'pending_approval',
                'board_id', found_board_id,
                'message', 'Join request re-submitted to project owner for approval.'
            );
        END IF;
    END IF;

    -- 5. Insert join request for manual owner approval
    INSERT INTO public.board_join_requests (board_id, user_id, status)
    VALUES (found_board_id, user_id_val, 'pending');

    RETURN jsonb_build_object(
        'success', true,
        'status', 'pending_approval',
        'board_id', found_board_id,
        'message', 'Join request submitted! The project owner must approve your request before access is granted.'
    );
END;
$$;

-- ============================================================================
-- 5. ATOMIC FUNCTIONS: OWNER APPROVAL & REJECTION
-- ============================================================================
CREATE OR REPLACE FUNCTION public.approve_board_join_request(
    request_id_input uuid, 
    assigned_role_input text DEFAULT 'client'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    target_req record;
    caller_id uuid;
    is_authorized boolean;
BEGIN
    caller_id := auth.uid();
    IF caller_id IS NULL THEN
        RETURN jsonb_build_object('success', false, 'message', 'Not authenticated.');
    END IF;

    SELECT * INTO target_req FROM public.board_join_requests WHERE id = request_id_input;
    IF target_req.id IS NULL THEN
        RETURN jsonb_build_object('success', false, 'message', 'Request not found.');
    END IF;

    -- Verify caller is Owner or Co-Admin/Lead
    SELECT (created_by = caller_id) INTO is_authorized FROM public.boards WHERE id = target_req.board_id;
    IF NOT COALESCE(is_authorized, false) THEN
        SELECT EXISTS (
            SELECT 1 FROM public.board_members 
            WHERE board_id = target_req.board_id AND user_id = caller_id AND role IN ('owner', 'lead')
        ) INTO is_authorized;
    END IF;

    IF NOT COALESCE(is_authorized, false) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Only Project Owners and Co-Admins can approve join requests.');
    END IF;

    -- Grant membership into board_members
    INSERT INTO public.board_members (board_id, user_id, role)
    VALUES (target_req.board_id, target_req.user_id, assigned_role_input)
    ON CONFLICT (board_id, user_id) 
    DO UPDATE SET role = EXCLUDED.role;

    -- Mark request as approved
    UPDATE public.board_join_requests 
    SET status = 'approved', reviewed_by = caller_id, reviewed_at = now()
    WHERE id = target_req.id;

    RETURN jsonb_build_object('success', true, 'board_id', target_req.board_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.reject_board_join_request(request_id_input uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    target_req record;
    caller_id uuid;
    is_authorized boolean;
BEGIN
    caller_id := auth.uid();
    IF caller_id IS NULL THEN
        RETURN jsonb_build_object('success', false, 'message', 'Not authenticated.');
    END IF;

    SELECT * INTO target_req FROM public.board_join_requests WHERE id = request_id_input;
    IF target_req.id IS NULL THEN
        RETURN jsonb_build_object('success', false, 'message', 'Request not found.');
    END IF;

    SELECT (created_by = caller_id) INTO is_authorized FROM public.boards WHERE id = target_req.board_id;
    IF NOT COALESCE(is_authorized, false) THEN
        SELECT EXISTS (
            SELECT 1 FROM public.board_members 
            WHERE board_id = target_req.board_id AND user_id = caller_id AND role IN ('owner', 'lead')
        ) INTO is_authorized;
    END IF;

    IF NOT COALESCE(is_authorized, false) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Only Project Owners and Co-Admins can reject join requests.');
    END IF;

    UPDATE public.board_join_requests 
    SET status = 'rejected', reviewed_by = caller_id, reviewed_at = now()
    WHERE id = target_req.id;

    RETURN jsonb_build_object('success', true);
END;
$$;
```

After pasting and clicking **Run**, your Supabase backend will have the manual owner confirmation security gate configured!

---

## 8. Delta Update: One-Time Invite Code Invalidation & Project Lock Gate (Run this if you already ran Section 7)

If you have already executed Section 7 previously, **only run the SQL query block below**. You do not need to re-run any earlier sections.

This script updates the `join_board_by_invite_code` RPC function to:
1. **Invalidate/Rotate Invite Code On Use**: The code rotates to a new randomized code immediately once submitted, making invite codes strictly single-use so leaked codes cannot be abused.
2. **Block Locked Projects**: Enforces the project lock (`is_locked`) gate and returns `"This project is at full capacity and closed to new members."` if anyone tries to join a locked project.

```sql
-- ============================================================================
-- DELTA UPGRADE: ONE-TIME INVITE CODE ROTATION & PROJECT LOCK GATE
-- ============================================================================
CREATE OR REPLACE FUNCTION public.join_board_by_invite_code(code_input text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    target_board record;
    user_id_val uuid;
    existing_member record;
    existing_request record;
    found_board_id uuid;
    target_role text := 'developer';
BEGIN
    user_id_val := auth.uid();
    IF user_id_val IS NULL THEN
        RETURN jsonb_build_object('success', false, 'message', 'User not authenticated.');
    END IF;

    -- 1. Try to find board by direct invite_code (case-insensitive)
    SELECT * INTO target_board FROM public.boards 
    WHERE UPPER(invite_code) = UPPER(TRIM(code_input)) 
    LIMIT 1;

    IF target_board.id IS NOT NULL THEN
        found_board_id := target_board.id;
    ELSE
        -- 2. Try to find pending invitation by invite_code
        SELECT board_id, role INTO found_board_id, target_role FROM public.board_invitations
        WHERE UPPER(invite_code) = UPPER(TRIM(code_input)) AND status = 'pending'
        LIMIT 1;
    END IF;

    IF found_board_id IS NULL THEN
        RETURN jsonb_build_object('success', false, 'message', 'Invalid or expired invite code.');
    END IF;

    -- 3. Check if project is locked (Full Capacity / Closed to new members)
    IF target_board.id IS NOT NULL AND COALESCE((target_board.rules->>'is_locked')::boolean, false) = true THEN
        RETURN jsonb_build_object(
            'success', false,
            'message', 'This project is at full capacity and closed to new members.'
        );
    END IF;

    -- 4. Check if already an active member
    SELECT * INTO existing_member FROM public.board_members 
    WHERE board_id = found_board_id AND user_id = user_id_val;

    IF existing_member.id IS NOT NULL THEN
        RETURN jsonb_build_object(
            'success', true,
            'status', 'already_member',
            'board_id', found_board_id,
            'message', 'You are already a member of this workspace.'
        );
    END IF;

    -- 5. Check if join request is already pending or was rejected
    SELECT * INTO existing_request FROM public.board_join_requests 
    WHERE board_id = found_board_id AND user_id = user_id_val;

    IF existing_request.id IS NOT NULL THEN
        IF existing_request.status = 'pending' THEN
            RETURN jsonb_build_object(
                'success', true,
                'status', 'pending_approval',
                'board_id', found_board_id,
                'message', 'Join request already submitted. Awaiting project owner confirmation.'
            );
        ELSIF existing_request.status = 'rejected' THEN
            UPDATE public.board_join_requests 
            SET status = 'pending', requested_at = now(), reviewed_by = NULL, reviewed_at = NULL
            WHERE id = existing_request.id;

            -- Invalidate/rotate invite code immediately upon submission
            IF target_board.id IS NOT NULL THEN
                UPDATE public.boards
                SET invite_code = 'SYT-' || upper(substring(md5(random()::text) from 1 for 6))
                WHERE id = target_board.id;
            END IF;

            RETURN jsonb_build_object(
                'success', true,
                'status', 'pending_approval',
                'board_id', found_board_id,
                'message', 'Join request re-submitted to project owner for approval.'
            );
        END IF;
    END IF;

    -- 6. Insert join request for manual owner approval
    INSERT INTO public.board_join_requests (board_id, user_id, status)
    VALUES (found_board_id, user_id_val, 'pending');

    -- Invalidate/rotate invite code immediately (single-use token security)
    IF target_board.id IS NOT NULL THEN
        UPDATE public.boards
        SET invite_code = 'SYT-' || upper(substring(md5(random()::text) from 1 for 6))
        WHERE id = target_board.id;
    END IF;

    RETURN jsonb_build_object(
        'success', true,
        'status', 'pending_approval',
        'board_id', found_board_id,
        'message', 'Join request submitted! The project owner must approve your request before access is granted.'
    );
END;
$$;
```

---

## 9. Delta Update: Audit Trail Persistence & Owner RLS Fix (Run this if audit events disappear across accounts)

If audit trail activities were not persisting or disappeared when switching accounts, run this SQL script in the **Supabase SQL Editor**. It ensures both board creators and board members have permissions to insert and view task audit activities:

```sql
-- ============================================================================
-- AUDIT TRAIL RLS POLICIES (Allow Both Board Creators & Members)
-- ============================================================================
-- Ensure task_activities table exists
CREATE TABLE IF NOT EXISTS public.task_activities (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    card_id UUID NOT NULL REFERENCES public.cards(id) ON DELETE CASCADE,
    board_id UUID NOT NULL REFERENCES public.boards(id) ON DELETE CASCADE,
    actor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    action_type TEXT NOT NULL,
    description TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.task_activities ENABLE ROW LEVEL SECURITY;

-- Board members AND project creators can view audit trail
DROP POLICY IF EXISTS "Board members can view audit trail" ON public.task_activities;
CREATE POLICY "Board members can view audit trail"
    ON public.task_activities FOR SELECT TO authenticated
    USING (public.is_board_member(board_id) OR EXISTS (
        SELECT 1 FROM public.boards WHERE id = board_id AND created_by = auth.uid()
    ));

-- Actors can insert their own actions if they are member OR creator of the board
DROP POLICY IF EXISTS "Actors can insert audit records" ON public.task_activities;
CREATE POLICY "Actors can insert audit records"
    ON public.task_activities FOR INSERT TO authenticated
    WITH CHECK (auth.uid() = actor_id AND (public.is_board_member(board_id) OR EXISTS (
        SELECT 1 FROM public.boards WHERE id = board_id AND created_by = auth.uid()
    )));

-- Prevent tampering (Append-only enforcement)
DROP POLICY IF EXISTS "No updates on audit trail" ON public.task_activities;
CREATE POLICY "No updates on audit trail"
    ON public.task_activities FOR UPDATE TO authenticated USING (false);

DROP POLICY IF EXISTS "No deletes on audit trail" ON public.task_activities;
CREATE POLICY "No deletes on audit trail"
    ON public.task_activities FOR DELETE TO authenticated USING (false);
```


---

## 10. Delta Update: Cross-Account Realtime Sync, Owner Roster Backfill & Role-Aware RLS Hardening (Run ONLY this new section)

If you have already executed earlier sections, **only run the SQL script below** in the **Supabase SQL Editor**. It is 100% idempotent and configures:
1. **Owner Roster Backfill**: Ensures every board creator has an explicit `'owner'` row in `public.board_members` so owner names and collaborator pickers always sync across accounts.
2. **Role-Aware Backend RLS (OWASP A01)**: Enforces `Watcher`/`Viewer` read-only access, `Reporter` restrictions, `only_admin_can_create_tasks`, `only_admin_can_delete_tasks`, `only_handled_by_can_move_tasks`, and `require_verification_to_complete` directly at the PostgreSQL layer.
3. **Supabase Realtime Publication**: Streams live Postgres changes for `boards`, `board_members`, `lists`, `cards`, `task_activities`, and `board_join_requests` across connected accounts and devices.

```sql
-- ============================================================================
-- SECTION 10: REALTIME SYNC, OWNER ROSTER BACKFILL & ROLE-AWARE RLS HARDENING
-- ============================================================================

-- 1. Backfill missing Project Owners into board_members for full roster & picker sync
INSERT INTO public.board_members (board_id, user_id, role)
SELECT b.id, b.created_by, 'owner'
FROM public.boards b
ON CONFLICT (board_id, user_id)
DO UPDATE SET role = 'owner'
WHERE public.board_members.user_id = EXCLUDED.user_id
  AND EXISTS (
      SELECT 1 FROM public.boards b2
      WHERE b2.id = public.board_members.board_id
        AND b2.created_by = EXCLUDED.user_id
  );

-- 2. Upgrade is_board_member helper to include board creators & lock search_path
CREATE OR REPLACE FUNCTION public.is_board_member(lookup_board_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.boards
        WHERE id = lookup_board_id AND created_by = auth.uid()
    ) OR EXISTS (
        SELECT 1 FROM public.board_members
        WHERE board_id = lookup_board_id AND user_id = auth.uid()
    );
END;
$$;

-- 3. Role & Governance Helper Functions (Deny-by-Default Backend RBAC)
CREATE OR REPLACE FUNCTION public.get_board_role(lookup_board_id UUID)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_role TEXT;
    v_owner UUID;
BEGIN
    SELECT created_by INTO v_owner FROM public.boards WHERE id = lookup_board_id;
    IF v_owner IS NOT NULL AND v_owner = auth.uid() THEN
        RETURN 'owner';
    END IF;

    SELECT role INTO v_role
    FROM public.board_members
    WHERE board_id = lookup_board_id AND user_id = auth.uid()
    LIMIT 1;

    RETURN v_role;
END;
$$;

CREATE OR REPLACE FUNCTION public.is_board_admin(lookup_board_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_role TEXT;
BEGIN
    v_role := public.get_board_role(lookup_board_id);
    RETURN v_role IN ('owner', 'lead', 'co-admin');
END;
$$;

CREATE OR REPLACE FUNCTION public.can_create_board_card(lookup_board_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_role TEXT;
    v_rules JSONB;
BEGIN
    v_role := public.get_board_role(lookup_board_id);
    IF v_role IS NULL OR v_role IN ('client', 'watcher', 'viewer') THEN
        RETURN false;
    END IF;
    IF v_role IN ('owner', 'lead', 'co-admin', 'reporter') THEN
        RETURN true;
    END IF;

    SELECT rules INTO v_rules FROM public.boards WHERE id = lookup_board_id;
    IF v_role = 'developer' THEN
        RETURN NOT COALESCE((v_rules->>'only_admin_can_create_tasks')::boolean, false);
    END IF;
    RETURN false;
END;
$$;

DROP FUNCTION IF EXISTS public.can_update_board_card(UUID, UUID, UUID[], UUID, UUID[], UUID);
CREATE OR REPLACE FUNCTION public.can_update_board_card(
    card_id_input UUID,
    lookup_board_id UUID,
    target_list_id UUID,
    card_verified_by UUID[]
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_role TEXT;
    v_rules JSONB;
    v_is_done BOOLEAN := false;
    v_uid UUID := auth.uid();
    v_old_list_id UUID;
    v_old_handled_by UUID[];
    v_old_assigned_to UUID;
    v_old_spotted_by UUID;
BEGIN
    v_role := public.get_board_role(lookup_board_id);
    IF v_role IS NULL OR v_role IN ('client', 'watcher', 'viewer') THEN
        RETURN false;
    END IF;

    SELECT list_id, handled_by, assigned_to, spotted_by
    INTO v_old_list_id, v_old_handled_by, v_old_assigned_to, v_old_spotted_by
    FROM public.cards
    WHERE id = card_id_input;

    SELECT rules INTO v_rules FROM public.boards WHERE id = lookup_board_id;
    SELECT is_done_stage INTO v_is_done FROM public.lists WHERE id = target_list_id;

    -- Enforce peer verification rule before entering a Done stage
    IF COALESCE(v_is_done, false)
       AND (v_old_list_id IS DISTINCT FROM target_list_id)
       AND COALESCE((v_rules->>'require_verification_to_complete')::boolean, false)
       AND COALESCE(array_length(card_verified_by, 1), 0) = 0 THEN
        RETURN false;
    END IF;

    IF v_role IN ('owner', 'lead', 'co-admin') THEN
        RETURN true;
    END IF;

    IF v_role = 'developer' THEN
        -- Enforce assignee lock only when transitioning across stages so task handoffs still work
        IF (v_old_list_id IS DISTINCT FROM target_list_id)
           AND COALESCE((v_rules->>'only_handled_by_can_move_tasks')::boolean, false) THEN
            RETURN (v_uid = ANY(COALESCE(v_old_handled_by, '{}'::uuid[])))
                OR (v_old_assigned_to IS NOT NULL AND v_old_assigned_to = v_uid);
        END IF;
        RETURN true;
    END IF;

    IF v_role = 'reporter' THEN
        -- Reporters cannot move cards across stages, only update details on cards they spotted
        RETURN (v_old_list_id IS NOT DISTINCT FROM target_list_id)
           AND (v_old_spotted_by IS NOT NULL AND v_old_spotted_by = v_uid);
    END IF;

    RETURN false;
END;
$$;

CREATE OR REPLACE FUNCTION public.can_delete_board_card(lookup_board_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_role TEXT;
    v_rules JSONB;
BEGIN
    v_role := public.get_board_role(lookup_board_id);
    IF v_role IS NULL OR v_role IN ('client', 'watcher', 'viewer', 'reporter') THEN
        RETURN false;
    END IF;
    IF v_role IN ('owner', 'lead', 'co-admin') THEN
        RETURN true;
    END IF;

    SELECT rules INTO v_rules FROM public.boards WHERE id = lookup_board_id;
    IF NOT COALESCE((v_rules->>'only_admin_can_delete_tasks')::boolean, true) THEN
        RETURN v_role = 'developer';
    END IF;

    RETURN false;
END;
$$;

-- 4. Apply Strict Role-Aware RLS Policies on Boards, Lists & Cards
DROP POLICY IF EXISTS "Board owners and leads can update boards" ON public.boards;
CREATE POLICY "Board owners and leads can update boards"
    ON public.boards FOR UPDATE TO authenticated
    USING (public.is_board_admin(id))
    WITH CHECK (public.is_board_admin(id));

DROP POLICY IF EXISTS "Members view lists" ON public.lists;
CREATE POLICY "Members view lists"
    ON public.lists FOR SELECT TO authenticated
    USING (public.is_board_member(board_id));

DROP POLICY IF EXISTS "Members mutate lists" ON public.lists;
DROP POLICY IF EXISTS "Admins manage lists" ON public.lists;
CREATE POLICY "Admins manage lists"
    ON public.lists FOR ALL TO authenticated
    USING (public.is_board_admin(board_id))
    WITH CHECK (public.is_board_admin(board_id));

DROP POLICY IF EXISTS "Members view cards" ON public.cards;
CREATE POLICY "Members view cards"
    ON public.cards FOR SELECT TO authenticated
    USING (public.is_board_member(board_id));

DROP POLICY IF EXISTS "Members mutate cards" ON public.cards;
DROP POLICY IF EXISTS "Authorized roles create cards" ON public.cards;
DROP POLICY IF EXISTS "Authorized roles update cards" ON public.cards;
DROP POLICY IF EXISTS "Authorized roles delete cards" ON public.cards;

CREATE POLICY "Authorized roles create cards"
    ON public.cards FOR INSERT TO authenticated
    WITH CHECK (public.can_create_board_card(board_id));

CREATE POLICY "Authorized roles update cards"
    ON public.cards FOR UPDATE TO authenticated
    USING (public.is_board_member(board_id) AND public.get_board_role(board_id) NOT IN ('client', 'watcher', 'viewer'))
    WITH CHECK (public.can_update_board_card(id, board_id, list_id, verified_by));

CREATE POLICY "Authorized roles delete cards"
    ON public.cards FOR DELETE TO authenticated
    USING (public.can_delete_board_card(board_id));

-- 5. Enable Supabase Realtime Publication Idempotently
DO $$
DECLARE
    tbl TEXT;
BEGIN
    FOREACH tbl IN ARRAY ARRAY[
        'boards',
        'board_members',
        'lists',
        'cards',
        'task_activities',
        'board_join_requests'
    ]
    LOOP
        IF NOT EXISTS (
            SELECT 1
            FROM pg_publication_tables
            WHERE pubname = 'supabase_realtime'
              AND schemaname = 'public'
              AND tablename = tbl
        ) THEN
            EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I', tbl);
        END IF;
    END LOOP;
END $$;
```


---

## 11. Delta Update: Task Authorship (`created_by`), Manual `Spotted By`, Non-Handler Reviewer Guard & Creator-Only Edit Governance (Run ONLY this new section)

If you have already executed Sections 1–10, **only run the SQL script below** in your **Supabase SQL Editor**. It is 100% idempotent and configures:
1. **Task Authorship Separation (`created_by`)**: Adds `created_by` to `public.cards` (separate from manual `spotted_by` / `reporter_id`) and backfills existing tasks from `task_activities` (`action_type = 'created'`) or the project owner.
2. **Admin-Only `Spotted By` & Non-Handler `Verified By` Enforcement**: Blocks non-admins from setting `spotted_by` or `verified_by`, and enforces at the database level that `verified_by` only contains non-handler collaborators (`reporter` or `client`/`watcher` roles, never `'developer'` or `handled_by` assignees).
3. **Stage-Move Auto-Handler vs. Creator-Only Task Editing RLS**: Allows authorized Handlers to move stages (and auto-join `handled_by`) while strictly enforcing `only_admin_can_create_tasks` and the nested `only_creator_or_admin_can_edit_tasks` rule on task detail & collaborator edits.

```sql
-- ============================================================================
-- SECTION 11: TASK AUTHORSHIP, NON-HANDLER REVIEWER GUARD & NESTED EDIT RLS
-- ============================================================================

-- 1. Add immutable task authorship column (separate from manual spotted_by)
ALTER TABLE public.cards
ADD COLUMN IF NOT EXISTS created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL DEFAULT auth.uid();

-- Backfill existing cards using audit creation records or board owner
UPDATE public.cards c
SET created_by = COALESCE(
    (
        SELECT ta.actor_id
        FROM public.task_activities ta
        WHERE ta.card_id = c.id AND ta.action_type = 'created'
        ORDER BY ta.created_at ASC
        LIMIT 1
    ),
    (
        SELECT b.created_by
        FROM public.boards b
        WHERE b.id = c.board_id
    )
)
WHERE c.created_by IS NULL;

-- 2. Upgrade Card Update Guard with Authorship, Reviewer Segregation & Stage-Move Isolation
CREATE OR REPLACE FUNCTION public.can_update_board_card_v2(
    card_id_input UUID,
    lookup_board_id UUID,
    target_list_id UUID,
    new_created_by UUID,
    new_title TEXT,
    new_description TEXT,
    new_issue_type TEXT,
    new_priority TEXT,
    new_story_points SMALLINT,
    new_start_date TIMESTAMPTZ,
    new_due_date TIMESTAMPTZ,
    new_handled_by UUID[],
    new_spotted_by UUID,
    new_verified_by UUID[],
    new_watched_by UUID[]
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_role TEXT;
    v_rules JSONB;
    v_is_done BOOLEAN := false;
    v_uid UUID := auth.uid();
    v_old RECORD;
    v_non_move_changed BOOLEAN := false;
    v_has_handler_verifier BOOLEAN := false;
BEGIN
    v_role := public.get_board_role(lookup_board_id);
    IF v_role IS NULL OR v_role IN ('client', 'watcher', 'viewer') THEN
        RETURN false;
    END IF;

    SELECT * INTO v_old FROM public.cards WHERE id = card_id_input;
    IF v_old.id IS NULL THEN
        RETURN false;
    END IF;

    -- Prevent forging or overwriting task creator authorship
    IF v_old.created_by IS NOT NULL AND new_created_by IS DISTINCT FROM v_old.created_by THEN
        RETURN false;
    END IF;

    SELECT rules INTO v_rules FROM public.boards WHERE id = lookup_board_id;
    SELECT is_done_stage INTO v_is_done FROM public.lists WHERE id = target_list_id;

    -- Enforce segregation of duties on Verified By: never allow Handlers (developer role or handled_by)
    IF COALESCE(array_length(new_verified_by, 1), 0) > 0
       AND (new_verified_by IS DISTINCT FROM v_old.verified_by) THEN
        IF new_verified_by && COALESCE(new_handled_by, '{}'::uuid[]) THEN
            RETURN false;
        END IF;

        SELECT EXISTS (
            SELECT 1
            FROM unnest(new_verified_by) AS verifier_uid
            WHERE NOT EXISTS (
                SELECT 1
                FROM public.board_members bm
                WHERE bm.board_id = lookup_board_id
                  AND bm.user_id = verifier_uid
                  AND bm.role IN ('reporter', 'client', 'watcher')
            )
        ) INTO v_has_handler_verifier;

        IF v_has_handler_verifier THEN
            RETURN false;
        END IF;
    END IF;

    -- Enforce peer verification rule before entering a Done stage
    IF COALESCE(v_is_done, false)
       AND (v_old.list_id IS DISTINCT FROM target_list_id)
       AND COALESCE((v_rules->>'require_verification_to_complete')::boolean, false)
       AND COALESCE(array_length(new_verified_by, 1), 0) = 0 THEN
        RETURN false;
    END IF;

    -- Owners and Co-Admins have full task & collaborator privileges
    IF v_role IN ('owner', 'lead', 'co-admin') THEN
        RETURN true;
    END IF;

    -- Non-admins can NEVER modify Spotted By or Verified By
    IF (new_spotted_by IS DISTINCT FROM v_old.spotted_by)
       OR (new_verified_by IS DISTINCT FROM v_old.verified_by) THEN
        RETURN false;
    END IF;

    -- Check whether any non-stage-move fields changed
    v_non_move_changed :=
        (new_title IS DISTINCT FROM v_old.title)
        OR (new_description IS DISTINCT FROM v_old.description)
        OR (new_issue_type IS DISTINCT FROM v_old.issue_type)
        OR (new_priority IS DISTINCT FROM v_old.priority)
        OR (new_story_points IS DISTINCT FROM v_old.story_points)
        OR (new_start_date IS DISTINCT FROM v_old.start_date)
        OR (new_due_date IS DISTINCT FROM v_old.due_date)
        OR (new_watched_by IS DISTINCT FROM v_old.watched_by)
        OR NOT (COALESCE(v_old.handled_by, '{}'::uuid[]) <@ COALESCE(new_handled_by, '{}'::uuid[]))
        OR NOT (COALESCE(new_handled_by, '{}'::uuid[]) <@ (COALESCE(v_old.handled_by, '{}'::uuid[]) || v_uid));

    -- Case A: Pure Kanban Stage Move (with optional auto-self-assignment to handled_by)
    IF (v_old.list_id IS DISTINCT FROM target_list_id) AND NOT v_non_move_changed THEN
        IF v_role = 'developer' THEN
            IF COALESCE((v_rules->>'only_handled_by_can_move_tasks')::boolean, false) THEN
                RETURN (v_uid = ANY(COALESCE(v_old.handled_by, '{}'::uuid[])))
                    OR (v_old.assigned_to IS NOT NULL AND v_old.assigned_to = v_uid);
            END IF;
            RETURN true;
        END IF;
        RETURN false;
    END IF;

    -- Case B: Task Detail / Schedule / Collaborator (Handled By & Watched By) Edit
    IF COALESCE((v_rules->>'only_admin_can_create_tasks')::boolean, false) THEN
        RETURN false;
    END IF;

    IF COALESCE((v_rules->>'only_creator_or_admin_can_edit_tasks')::boolean, false)
       AND (v_old.created_by IS DISTINCT FROM v_uid) THEN
        RETURN false;
    END IF;

    IF v_role = 'developer' THEN
        RETURN true;
    END IF;

    IF v_role = 'reporter' THEN
        RETURN (v_old.list_id IS NOT DISTINCT FROM target_list_id)
           AND (v_old.created_by IS NOT NULL AND v_old.created_by = v_uid)
           AND (new_handled_by IS NOT DISTINCT FROM v_old.handled_by)
           AND (new_watched_by IS NOT DISTINCT FROM v_old.watched_by);
    END IF;

    RETURN false;
END;
$$;

-- 3. Bind Upgraded Insert & Update Policies to public.cards
DROP POLICY IF EXISTS "Authorized roles create cards" ON public.cards;
CREATE POLICY "Authorized roles create cards"
    ON public.cards FOR INSERT TO authenticated
    WITH CHECK (
        public.can_create_board_card(board_id)
        AND (created_by IS NULL OR created_by = auth.uid())
        AND (
            public.is_board_admin(board_id)
            OR (spotted_by IS NULL AND COALESCE(array_length(verified_by, 1), 0) = 0)
        )
    );

DROP POLICY IF EXISTS "Authorized roles update cards" ON public.cards;
CREATE POLICY "Authorized roles update cards"
    ON public.cards FOR UPDATE TO authenticated
    USING (
        public.is_board_member(board_id)
        AND public.get_board_role(board_id) NOT IN ('client', 'watcher', 'viewer')
    )
    WITH CHECK (
        public.can_update_board_card_v2(
            id,
            board_id,
            list_id,
            created_by,
            title,
            description,
            issue_type,
            priority,
            story_points,
            start_date,
            due_date,
            handled_by,
            spotted_by,
            verified_by,
            watched_by
        )
    );
```


---

## 12. Delta Update: Per-Task Completed Lock (`is_locked`) & Done-Stage Verification Exemption (Run ONLY this new section)

If you have already executed Sections 1–11, **only run the SQL script below** in your **Supabase SQL Editor**. It is 100% idempotent and configures:
1. **Per-Task Completed Lock (`cards.is_locked`)**: Adds an explicit `is_locked` flag to `public.cards` so Owners and Co-Admins can freeze individual tasks that have reached the `Done` stage without locking the entire board.
2. **Backend Lock Enforcement (OWASP A01)**: Rejects all edits, stage moves, collaborator changes, and deletions on locked cards until an Owner or Co-Admin explicitly unlocks the task.
3. **Done-Stage Exemption Guard**: Ensures peer verification (`require_verification_to_complete`) is only checked when *entering* a `Done` stage from a non-Done stage, so previously completed tasks remain valid even when the rule is re-enabled.

```sql
-- ============================================================================
-- SECTION 12: PER-TASK COMPLETED LOCK (cards.is_locked) & DONE EXEMPTION RLS
-- ============================================================================

-- 1. Add per-task lock column on public.cards
ALTER TABLE public.cards
ADD COLUMN IF NOT EXISTS is_locked BOOLEAN NOT NULL DEFAULT false;

-- 2. Upgrade Card Update Guard with Per-Task Lock & Done-Stage Exemption
CREATE OR REPLACE FUNCTION public.can_update_board_card_v3(
    card_id_input UUID,
    lookup_board_id UUID,
    target_list_id UUID,
    new_created_by UUID,
    new_title TEXT,
    new_description TEXT,
    new_issue_type TEXT,
    new_priority TEXT,
    new_story_points SMALLINT,
    new_start_date TIMESTAMPTZ,
    new_due_date TIMESTAMPTZ,
    new_handled_by UUID[],
    new_spotted_by UUID,
    new_verified_by UUID[],
    new_watched_by UUID[],
    new_is_locked BOOLEAN
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_role TEXT;
    v_rules JSONB;
    v_is_done BOOLEAN := false;
    v_old_is_done BOOLEAN := false;
    v_uid UUID := auth.uid();
    v_old RECORD;
    v_non_move_changed BOOLEAN := false;
    v_has_handler_verifier BOOLEAN := false;
BEGIN
    v_role := public.get_board_role(lookup_board_id);
    IF v_role IS NULL OR v_role IN ('client', 'watcher', 'viewer') THEN
        RETURN false;
    END IF;

    SELECT * INTO v_old FROM public.cards WHERE id = card_id_input;
    IF v_old.id IS NULL THEN
        RETURN false;
    END IF;

    -- Resolve Done-stage status for both previous and target stages
    SELECT (COALESCE(is_done_stage, false) OR LOWER(TRIM(title)) = 'done')
    INTO v_is_done
    FROM public.lists
    WHERE id = target_list_id;

    SELECT (COALESCE(is_done_stage, false) OR LOWER(TRIM(title)) = 'done')
    INTO v_old_is_done
    FROM public.lists
    WHERE id = v_old.list_id;

    -- Only Owners and Co-Admins can lock or unlock a completed task (and only while in Done stage)
    IF COALESCE(new_is_locked, false) IS DISTINCT FROM COALESCE(v_old.is_locked, false) THEN
        IF v_role NOT IN ('owner', 'lead', 'co-admin') THEN
            RETURN false;
        END IF;
        IF COALESCE(new_is_locked, false) = true THEN
            IF NOT COALESCE(v_is_done, false) OR (v_old.list_id IS DISTINCT FROM target_list_id) THEN
                RETURN false;
            END IF;
        END IF;
    END IF;

    -- Freeze all edits and stage changes while a card remains locked
    IF COALESCE(v_old.is_locked, false) = true AND COALESCE(new_is_locked, false) = true THEN
        RETURN false;
    END IF;

    -- Prevent forging or overwriting task creator authorship
    IF v_old.created_by IS NOT NULL AND new_created_by IS DISTINCT FROM v_old.created_by THEN
        RETURN false;
    END IF;

    SELECT rules INTO v_rules FROM public.boards WHERE id = lookup_board_id;

    -- Enforce segregation of duties on Verified By: never allow Handlers (developer role or handled_by)
    IF COALESCE(array_length(new_verified_by, 1), 0) > 0
       AND (new_verified_by IS DISTINCT FROM v_old.verified_by) THEN
        IF new_verified_by && COALESCE(new_handled_by, '{}'::uuid[]) THEN
            RETURN false;
        END IF;

        SELECT EXISTS (
            SELECT 1
            FROM unnest(new_verified_by) AS verifier_uid
            WHERE NOT EXISTS (
                SELECT 1
                FROM public.board_members bm
                WHERE bm.board_id = lookup_board_id
                  AND bm.user_id = verifier_uid
                  AND bm.role IN ('reporter', 'client', 'watcher')
            )
        ) INTO v_has_handler_verifier;

        IF v_has_handler_verifier THEN
            RETURN false;
        END IF;
    END IF;

    -- Enforce peer verification rule ONLY when entering a Done stage from a non-Done stage
    IF COALESCE(v_is_done, false)
       AND NOT COALESCE(v_old_is_done, false)
       AND (v_old.list_id IS DISTINCT FROM target_list_id)
       AND COALESCE((v_rules->>'require_verification_to_complete')::boolean, false)
       AND COALESCE(array_length(new_verified_by, 1), 0) = 0 THEN
        RETURN false;
    END IF;

    -- Owners and Co-Admins have full task & collaborator privileges (unless task is locked, handled above)
    IF v_role IN ('owner', 'lead', 'co-admin') THEN
        RETURN true;
    END IF;

    -- Non-admins can NEVER modify Spotted By or Verified By
    IF (new_spotted_by IS DISTINCT FROM v_old.spotted_by)
       OR (new_verified_by IS DISTINCT FROM v_old.verified_by) THEN
        RETURN false;
    END IF;

    -- Check whether any non-stage-move fields changed
    v_non_move_changed :=
        (new_title IS DISTINCT FROM v_old.title)
        OR (new_description IS DISTINCT FROM v_old.description)
        OR (new_issue_type IS DISTINCT FROM v_old.issue_type)
        OR (new_priority IS DISTINCT FROM v_old.priority)
        OR (new_story_points IS DISTINCT FROM v_old.story_points)
        OR (new_start_date IS DISTINCT FROM v_old.start_date)
        OR (new_due_date IS DISTINCT FROM v_old.due_date)
        OR (new_watched_by IS DISTINCT FROM v_old.watched_by)
        OR NOT (COALESCE(v_old.handled_by, '{}'::uuid[]) <@ COALESCE(new_handled_by, '{}'::uuid[]))
        OR NOT (COALESCE(new_handled_by, '{}'::uuid[]) <@ (COALESCE(v_old.handled_by, '{}'::uuid[]) || v_uid));

    -- Case A: Pure Kanban Stage Move (with optional auto-self-assignment to handled_by)
    IF (v_old.list_id IS DISTINCT FROM target_list_id) AND NOT v_non_move_changed THEN
        IF v_role = 'developer' THEN
            IF COALESCE((v_rules->>'only_handled_by_can_move_tasks')::boolean, false) THEN
                RETURN (v_uid = ANY(COALESCE(v_old.handled_by, '{}'::uuid[])))
                    OR (v_old.assigned_to IS NOT NULL AND v_old.assigned_to = v_uid);
            END IF;
            RETURN true;
        END IF;
        RETURN false;
    END IF;

    -- Case B: Task Detail / Schedule / Collaborator (Handled By & Watched By) Edit
    IF COALESCE((v_rules->>'only_admin_can_create_tasks')::boolean, false) THEN
        RETURN false;
    END IF;

    IF COALESCE((v_rules->>'only_creator_or_admin_can_edit_tasks')::boolean, false)
       AND (v_old.created_by IS DISTINCT FROM v_uid) THEN
        RETURN false;
    END IF;

    IF v_role = 'developer' THEN
        RETURN true;
    END IF;

    IF v_role = 'reporter' THEN
        RETURN (v_old.list_id IS NOT DISTINCT FROM target_list_id)
           AND (v_old.created_by IS NOT NULL AND v_old.created_by = v_uid)
           AND (new_handled_by IS NOT DISTINCT FROM v_old.handled_by)
           AND (new_watched_by IS NOT DISTINCT FROM v_old.watched_by);
    END IF;

    RETURN false;
END;
$$;

-- 3. Upgrade Delete Guard so locked cards cannot be deleted until unlocked
CREATE OR REPLACE FUNCTION public.can_delete_board_card_v2(
    lookup_board_id UUID,
    card_is_locked BOOLEAN
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_role TEXT;
    v_rules JSONB;
BEGIN
    IF COALESCE(card_is_locked, false) = true THEN
        RETURN false;
    END IF;

    v_role := public.get_board_role(lookup_board_id);
    IF v_role IS NULL OR v_role IN ('client', 'watcher', 'viewer', 'reporter') THEN
        RETURN false;
    END IF;
    IF v_role IN ('owner', 'lead', 'co-admin') THEN
        RETURN true;
    END IF;

    SELECT rules INTO v_rules FROM public.boards WHERE id = lookup_board_id;
    IF NOT COALESCE((v_rules->>'only_admin_can_delete_tasks')::boolean, true) THEN
        RETURN v_role = 'developer';
    END IF;

    RETURN false;
END;
$$;

-- 4. Rebind Update & Delete Policies on public.cards
DROP POLICY IF EXISTS "Authorized roles update cards" ON public.cards;
CREATE POLICY "Authorized roles update cards"
    ON public.cards FOR UPDATE TO authenticated
    USING (
        public.is_board_member(board_id)
        AND public.get_board_role(board_id) NOT IN ('client', 'watcher', 'viewer')
    )
    WITH CHECK (
        public.can_update_board_card_v3(
            id,
            board_id,
            list_id,
            created_by,
            title,
            description,
            issue_type,
            priority,
            story_points,
            start_date,
            due_date,
            handled_by,
            spotted_by,
            verified_by,
            watched_by,
            is_locked
        )
    );

DROP POLICY IF EXISTS "Authorized roles delete cards" ON public.cards;
CREATE POLICY "Authorized roles delete cards"
    ON public.cards FOR DELETE TO authenticated
    USING (public.can_delete_board_card_v2(board_id, is_locked));
```


---

## 13. Delta Update: Completion SLA Trigger, Permanent `Finished Late` Tracking & Owner-Only Done Schedule Lock (Run ONLY this new section)

If you have already executed Sections 1–12, **only run the SQL script below** in your **Supabase SQL Editor**. It is 100% idempotent and configures:
1. **Late Completion Persistence (`completed_late`, `completed_at`)**: Tracks exact completion timestamp and permanently flags any task moved into a `Done` stage past its `due_date` as `completed_late = true`.
2. **Server-Side SLA Trigger (`enforce_card_completion_sla`)**: Automatically stamps `completed_at` and `completed_late = true` inside PostgreSQL when a task enters a `Done` stage late, and prevents non-owners from spoofing or clearing `completed_late`.
3. **Owner-Only Done Schedule Lock (`can_update_board_card_v4`)**: Even when `only_admin_can_create_tasks` is turned off, only the **Project Owner** (`boards.created_by = auth.uid()`) can modify `start_date`, `due_date`, or `completed_late` on a task that is in a `Done` stage or already marked `completed_late = true` — blocking both Handlers and Co-Admins.

```sql
-- ============================================================================
-- SECTION 13: COMPLETION SLA TRIGGER & OWNER-ONLY DONE SCHEDULE LOCK RLS
-- ============================================================================

-- 1. Add permanent completion SLA columns on public.cards
ALTER TABLE public.cards
ADD COLUMN IF NOT EXISTS completed_late BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN IF NOT EXISTS completed_at TIMESTAMPTZ;

-- Backfill completed_late for existing cards currently residing in a Done stage past due_date
UPDATE public.cards c
SET
    completed_at = COALESCE(c.completed_at, c.updated_at, c.created_at),
    completed_late = CASE
        WHEN c.due_date IS NOT NULL
             AND (COALESCE(c.completed_at, c.updated_at, c.created_at) AT TIME ZONE 'UTC')::date > (c.due_date AT TIME ZONE 'UTC')::date
        THEN true
        ELSE c.completed_late
    END
FROM public.lists l
WHERE c.list_id = l.id
  AND (COALESCE(l.is_done_stage, false) = true OR LOWER(TRIM(l.title)) = 'done');

-- 2. Server-Side Trigger to Compute & Preserve Finished-Late Flag
CREATE OR REPLACE FUNCTION public.enforce_card_completion_sla()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_new_is_done BOOLEAN := false;
    v_old_is_done BOOLEAN := false;
    v_is_owner BOOLEAN := false;
    v_now TIMESTAMPTZ := timezone('utc'::text, now());
    v_effective_completed TIMESTAMPTZ;
BEGIN
    SELECT (COALESCE(is_done_stage, false) OR LOWER(TRIM(title)) = 'done')
    INTO v_new_is_done
    FROM public.lists
    WHERE id = NEW.list_id;

    IF TG_OP = 'UPDATE' THEN
        SELECT (COALESCE(is_done_stage, false) OR LOWER(TRIM(title)) = 'done')
        INTO v_old_is_done
        FROM public.lists
        WHERE id = OLD.list_id;
    END IF;

    SELECT EXISTS (
        SELECT 1 FROM public.boards
        WHERE id = NEW.board_id AND created_by = auth.uid()
    ) INTO v_is_owner;

    -- Stamp completion timestamp and permanent late flag when entering Done past due_date
    IF COALESCE(v_new_is_done, false) AND (TG_OP = 'INSERT' OR NOT COALESCE(v_old_is_done, false)) THEN
        NEW.completed_at := COALESCE(NEW.completed_at, v_now);
        IF NEW.due_date IS NOT NULL
           AND (NEW.completed_at AT TIME ZONE 'UTC')::date > (NEW.due_date AT TIME ZONE 'UTC')::date THEN
            NEW.completed_late := true;
        END IF;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        -- Preserve completed_at & permanent completed_late against non-owner tampering
        IF COALESCE(v_old_is_done, false) AND NOT COALESCE(v_is_owner, false) THEN
            NEW.completed_at := OLD.completed_at;
        END IF;

        IF COALESCE(OLD.completed_late, false) = true AND NOT COALESCE(v_is_owner, false) THEN
            NEW.completed_late := true;
        END IF;

        -- Recalculate cleanly if Project Owner intentionally adjusts due_date on a Done/late card
        IF COALESCE(v_is_owner, false)
           AND (COALESCE(v_new_is_done, false) OR COALESCE(OLD.completed_late, false))
           AND (NEW.due_date IS DISTINCT FROM OLD.due_date)
           AND NEW.due_date IS NOT NULL THEN
            v_effective_completed := COALESCE(NEW.completed_at, OLD.completed_at, v_now);
            NEW.completed_late := (v_effective_completed AT TIME ZONE 'UTC')::date > (NEW.due_date AT TIME ZONE 'UTC')::date;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_cards_enforce_completion_sla ON public.cards;
CREATE TRIGGER trg_cards_enforce_completion_sla
    BEFORE INSERT OR UPDATE ON public.cards
    FOR EACH ROW EXECUTE PROCEDURE public.enforce_card_completion_sla();

-- 3. Upgrade Card Update Guard with Owner-Only Schedule Lock on Done & Finished-Late Tasks
CREATE OR REPLACE FUNCTION public.can_update_board_card_v4(
    card_id_input UUID,
    lookup_board_id UUID,
    target_list_id UUID,
    new_created_by UUID,
    new_title TEXT,
    new_description TEXT,
    new_issue_type TEXT,
    new_priority TEXT,
    new_story_points SMALLINT,
    new_start_date TIMESTAMPTZ,
    new_due_date TIMESTAMPTZ,
    new_handled_by UUID[],
    new_spotted_by UUID,
    new_verified_by UUID[],
    new_watched_by UUID[],
    new_is_locked BOOLEAN,
    new_completed_late BOOLEAN
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_role TEXT;
    v_rules JSONB;
    v_is_done BOOLEAN := false;
    v_old_is_done BOOLEAN := false;
    v_uid UUID := auth.uid();
    v_old RECORD;
    v_non_move_changed BOOLEAN := false;
    v_has_handler_verifier BOOLEAN := false;
BEGIN
    v_role := public.get_board_role(lookup_board_id);
    IF v_role IS NULL OR v_role IN ('client', 'watcher', 'viewer') THEN
        RETURN false;
    END IF;

    SELECT * INTO v_old FROM public.cards WHERE id = card_id_input;
    IF v_old.id IS NULL THEN
        RETURN false;
    END IF;

    -- Resolve Done-stage status for both previous and target stages
    SELECT (COALESCE(is_done_stage, false) OR LOWER(TRIM(title)) = 'done')
    INTO v_is_done
    FROM public.lists
    WHERE id = target_list_id;

    SELECT (COALESCE(is_done_stage, false) OR LOWER(TRIM(title)) = 'done')
    INTO v_old_is_done
    FROM public.lists
    WHERE id = v_old.list_id;

    -- Only Owners and Co-Admins can lock or unlock a completed task (and only while in Done stage)
    IF COALESCE(new_is_locked, false) IS DISTINCT FROM COALESCE(v_old.is_locked, false) THEN
        IF v_role NOT IN ('owner', 'lead', 'co-admin') THEN
            RETURN false;
        END IF;
        IF COALESCE(new_is_locked, false) = true THEN
            IF NOT COALESCE(v_is_done, false) OR (v_old.list_id IS DISTINCT FROM target_list_id) THEN
                RETURN false;
            END IF;
        END IF;
    END IF;

    -- Freeze all edits and stage changes while a card remains locked
    IF COALESCE(v_old.is_locked, false) = true AND COALESCE(new_is_locked, false) = true THEN
        RETURN false;
    END IF;

    -- Tier 1 Schedule Integrity: ONLY Project Owner can alter dates of Done or Finished-Late tasks
    IF (COALESCE(v_old_is_done, false) OR COALESCE(v_is_done, false) OR COALESCE(v_old.completed_late, false))
       AND ((new_start_date IS DISTINCT FROM v_old.start_date) OR (new_due_date IS DISTINCT FROM v_old.due_date)) THEN
        IF v_role <> 'owner' THEN
            RETURN false;
        END IF;
    END IF;

    -- Only Project Owner can clear or manually stamp completed_late outside Done transition
    IF COALESCE(new_completed_late, false) = false AND COALESCE(v_old.completed_late, false) = true THEN
        IF v_role <> 'owner' THEN
            RETURN false;
        END IF;
    END IF;
    IF COALESCE(new_completed_late, false) = true
       AND COALESCE(v_old.completed_late, false) = false
       AND NOT COALESCE(v_is_done, false) THEN
        IF v_role <> 'owner' THEN
            RETURN false;
        END IF;
    END IF;

    -- Prevent forging or overwriting task creator authorship
    IF v_old.created_by IS NOT NULL AND new_created_by IS DISTINCT FROM v_old.created_by THEN
        RETURN false;
    END IF;

    SELECT rules INTO v_rules FROM public.boards WHERE id = lookup_board_id;

    -- Enforce segregation of duties on Verified By: never allow Handlers (developer role or handled_by)
    IF COALESCE(array_length(new_verified_by, 1), 0) > 0
       AND (new_verified_by IS DISTINCT FROM v_old.verified_by) THEN
        IF new_verified_by && COALESCE(new_handled_by, '{}'::uuid[]) THEN
            RETURN false;
        END IF;

        SELECT EXISTS (
            SELECT 1
            FROM unnest(new_verified_by) AS verifier_uid
            WHERE NOT EXISTS (
                SELECT 1
                FROM public.board_members bm
                WHERE bm.board_id = lookup_board_id
                  AND bm.user_id = verifier_uid
                  AND bm.role IN ('reporter', 'client', 'watcher')
            )
        ) INTO v_has_handler_verifier;

        IF v_has_handler_verifier THEN
            RETURN false;
        END IF;
    END IF;

    -- Enforce peer verification rule ONLY when entering a Done stage from a non-Done stage
    IF COALESCE(v_is_done, false)
       AND NOT COALESCE(v_old_is_done, false)
       AND (v_old.list_id IS DISTINCT FROM target_list_id)
       AND COALESCE((v_rules->>'require_verification_to_complete')::boolean, false)
       AND COALESCE(array_length(new_verified_by, 1), 0) = 0 THEN
        RETURN false;
    END IF;

    -- Owners and Co-Admins pass remaining task checks (date lock already enforced above)
    IF v_role IN ('owner', 'lead', 'co-admin') THEN
        RETURN true;
    END IF;

    -- Non-admins can NEVER modify Spotted By or Verified By
    IF (new_spotted_by IS DISTINCT FROM v_old.spotted_by)
       OR (new_verified_by IS DISTINCT FROM v_old.verified_by) THEN
        RETURN false;
    END IF;

    -- Check whether any non-stage-move fields changed
    v_non_move_changed :=
        (new_title IS DISTINCT FROM v_old.title)
        OR (new_description IS DISTINCT FROM v_old.description)
        OR (new_issue_type IS DISTINCT FROM v_old.issue_type)
        OR (new_priority IS DISTINCT FROM v_old.priority)
        OR (new_story_points IS DISTINCT FROM v_old.story_points)
        OR (new_start_date IS DISTINCT FROM v_old.start_date)
        OR (new_due_date IS DISTINCT FROM v_old.due_date)
        OR (new_watched_by IS DISTINCT FROM v_old.watched_by)
        OR NOT (COALESCE(v_old.handled_by, '{}'::uuid[]) <@ COALESCE(new_handled_by, '{}'::uuid[]))
        OR NOT (COALESCE(new_handled_by, '{}'::uuid[]) <@ (COALESCE(v_old.handled_by, '{}'::uuid[]) || v_uid));

    -- Case A: Pure Kanban Stage Move (with optional auto-self-assignment to handled_by)
    IF (v_old.list_id IS DISTINCT FROM target_list_id) AND NOT v_non_move_changed THEN
        IF v_role = 'developer' THEN
            IF COALESCE((v_rules->>'only_handled_by_can_move_tasks')::boolean, false) THEN
                RETURN (v_uid = ANY(COALESCE(v_old.handled_by, '{}'::uuid[])))
                    OR (v_old.assigned_to IS NOT NULL AND v_old.assigned_to = v_uid);
            END IF;
            RETURN true;
        END IF;
        RETURN false;
    END IF;

    -- Case B: Task Detail / Schedule / Collaborator (Handled By & Watched By) Edit
    IF COALESCE((v_rules->>'only_admin_can_create_tasks')::boolean, false) THEN
        RETURN false;
    END IF;

    IF COALESCE((v_rules->>'only_creator_or_admin_can_edit_tasks')::boolean, false)
       AND (v_old.created_by IS DISTINCT FROM v_uid) THEN
        RETURN false;
    END IF;

    IF v_role = 'developer' THEN
        RETURN true;
    END IF;

    IF v_role = 'reporter' THEN
        RETURN (v_old.list_id IS NOT DISTINCT FROM target_list_id)
           AND (v_old.created_by IS NOT NULL AND v_old.created_by = v_uid)
           AND (new_handled_by IS NOT DISTINCT FROM v_old.handled_by)
           AND (new_watched_by IS NOT DISTINCT FROM v_old.watched_by);
    END IF;

    RETURN false;
END;
$$;

-- 4. Rebind Update Policy to v4 Guard
DROP POLICY IF EXISTS "Authorized roles update cards" ON public.cards;
CREATE POLICY "Authorized roles update cards"
    ON public.cards FOR UPDATE TO authenticated
    USING (
        public.is_board_member(board_id)
        AND public.get_board_role(board_id) NOT IN ('client', 'watcher', 'viewer')
    )
    WITH CHECK (
        public.can_update_board_card_v4(
            id,
            board_id,
            list_id,
            created_by,
            title,
            description,
            issue_type,
            priority,
            story_points,
            start_date,
            due_date,
            handled_by,
            spotted_by,
            verified_by,
            watched_by,
            is_locked,
            completed_late
        )
    );
```


---

## 14. Delta Update: Persistent Client / Watcher Portal Sessions & Cross-Dashboard Client Requests (Run ONLY this new section)

If you have already executed Sections 1–13, **only run the SQL script below** in your **Supabase SQL Editor**. It is 100% idempotent and configures:
1. **`public.client_portal_sessions`**: Stores 256-bit CSPRNG `session_token` passes bound to a single board and client display name so clients enter an invite code only once and can auto-resume via local cache.
2. **`public.client_requests`**: Stores Client/Watcher requests (`feature_request`, `scope_change`, `bug_report`, `priority_escalation`, `general_inquiry`) with strict Admin-only RLS (`public.is_board_admin(board_id)`) so Handlers never access or mutate client requests.
3. **`SECURITY DEFINER` RPCs (`redeem_client_portal_code`, `fetch_client_portal_snapshot`, `submit_client_portal_request`)**: Enables read-only Client Portal monitoring & request submission for unauthenticated clients (`anon` / `authenticated`) without exposing `boards.invite_code`, member emails, or mutable write tables.

```sql
-- ============================================================================
-- SECTION 14: PERSISTENT CLIENT PORTAL SESSIONS & CLIENT REQUESTS SYSTEM
-- ============================================================================

-- 1. Persistent Client Access Pass Table
CREATE TABLE IF NOT EXISTS public.client_portal_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    board_id UUID NOT NULL REFERENCES public.boards(id) ON DELETE CASCADE,
    client_name TEXT NOT NULL DEFAULT 'Client Watcher',
    session_token TEXT NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    last_seen_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.client_portal_sessions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Admins manage client portal sessions" ON public.client_portal_sessions;
CREATE POLICY "Admins manage client portal sessions"
    ON public.client_portal_sessions FOR ALL TO authenticated
    USING (public.is_board_admin(board_id))
    WITH CHECK (public.is_board_admin(board_id));

-- 2. Cross-Dashboard Client Requests Table
CREATE TABLE IF NOT EXISTS public.client_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    board_id UUID NOT NULL REFERENCES public.boards(id) ON DELETE CASCADE,
    session_id UUID REFERENCES public.client_portal_sessions(id) ON DELETE SET NULL,
    requester_name TEXT NOT NULL DEFAULT 'Client Watcher',
    request_type TEXT NOT NULL DEFAULT 'feature_request'
        CHECK (request_type IN ('feature_request', 'scope_change', 'bug_report', 'priority_escalation', 'general_inquiry')),
    priority TEXT NOT NULL DEFAULT 'medium'
        CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    title TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'approved', 'rejected')),
    admin_response TEXT,
    reviewed_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    reviewed_at TIMESTAMPTZ,
    converted_card_id UUID REFERENCES public.cards(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.client_requests ENABLE ROW LEVEL SECURITY;

-- Strict RBAC (OWASP A01): Only Project Owners & Co-Admins can read or review client requests
DROP POLICY IF EXISTS "Admins view client requests" ON public.client_requests;
CREATE POLICY "Admins view client requests"
    ON public.client_requests FOR SELECT TO authenticated
    USING (public.is_board_admin(board_id));

DROP POLICY IF EXISTS "Admins review client requests" ON public.client_requests;
CREATE POLICY "Admins review client requests"
    ON public.client_requests FOR UPDATE TO authenticated
    USING (public.is_board_admin(board_id))
    WITH CHECK (public.is_board_admin(board_id));

-- 3. RPC: Redeem One-Time Project Invite Code for a Persistent Client Token
CREATE OR REPLACE FUNCTION public.redeem_client_portal_code(
    code_input TEXT,
    client_name_input TEXT DEFAULT 'Client Watcher'
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_board RECORD;
    v_owner_name TEXT;
    v_clean_name TEXT;
    v_token TEXT;
    v_new_invite_code TEXT;
BEGIN
    SELECT * INTO v_board
    FROM public.boards
    WHERE UPPER(invite_code) = UPPER(TRIM(COALESCE(code_input, '')))
    LIMIT 1;

    IF v_board.id IS NULL THEN
        RETURN jsonb_build_object(
            'success', false,
            'message', 'Invalid or expired project invite code.'
        );
    END IF;

    IF COALESCE((v_board.rules->>'is_locked')::boolean, false) = true THEN
        RETURN jsonb_build_object(
            'success', false,
            'message', 'This project is currently locked / closed to new viewers.'
        );
    END IF;

    v_clean_name := COALESCE(NULLIF(TRIM(client_name_input), ''), 'Client Watcher');
    v_token := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');

    INSERT INTO public.client_portal_sessions (board_id, client_name, session_token)
    VALUES (v_board.id, v_clean_name, v_token);

    -- Rotate single-use invite code immediately so leaked codes cannot be reused
    v_new_invite_code := 'SYT-' || upper(substring(replace(gen_random_uuid()::text, '-', '') from 1 for 6));
    UPDATE public.boards
    SET invite_code = v_new_invite_code
    WHERE id = v_board.id;

    SELECT COALESCE(NULLIF(TRIM(display_name), ''), 'Project Owner')
    INTO v_owner_name
    FROM public.profiles
    WHERE id = v_board.created_by;

    RETURN jsonb_build_object(
        'success', true,
        'session_token', v_token,
        'board_id', v_board.id,
        'board_name', v_board.name,
        'board_key', v_board.project_key,
        'owner_name', COALESCE(v_owner_name, 'Project Owner'),
        'client_name', v_clean_name
    );
END;
$$;

-- 4. RPC: Fetch Read-Only Client Portal Snapshot (Board, Stages, Tasks, Team & Requests)
CREATE OR REPLACE FUNCTION public.fetch_client_portal_snapshot(token_input TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_session RECORD;
    v_board RECORD;
    v_owner_name TEXT;
    v_lists JSONB;
    v_cards JSONB;
    v_members JSONB;
    v_activities JSONB;
    v_requests JSONB;
BEGIN
    SELECT * INTO v_session
    FROM public.client_portal_sessions
    WHERE session_token = TRIM(COALESCE(token_input, ''))
      AND is_active = true
    LIMIT 1;

    IF v_session.id IS NULL THEN
        RETURN jsonb_build_object(
            'success', false,
            'revoked', true,
            'message', 'This client access pass is invalid or was revoked by a Project Admin.'
        );
    END IF;

    SELECT * INTO v_board FROM public.boards WHERE id = v_session.board_id;
    IF v_board.id IS NULL THEN
        RETURN jsonb_build_object(
            'success', false,
            'revoked', true,
            'message', 'Project workspace no longer exists.'
        );
    END IF;

    UPDATE public.client_portal_sessions
    SET last_seen_at = timezone('utc'::text, now())
    WHERE id = v_session.id;

    SELECT COALESCE(NULLIF(TRIM(display_name), ''), 'Project Owner')
    INTO v_owner_name
    FROM public.profiles
    WHERE id = v_board.created_by;

    SELECT COALESCE(jsonb_agg(row_to_json(l) ORDER BY l.position ASC), '[]'::jsonb)
    INTO v_lists
    FROM (
        SELECT id, board_id, title, position, is_done_stage
        FROM public.lists
        WHERE board_id = v_board.id
    ) l;

    SELECT COALESCE(jsonb_agg(row_to_json(c) ORDER BY c.position ASC), '[]'::jsonb)
    INTO v_cards
    FROM (
        SELECT
            id, board_id, list_id, title, description, issue_type, priority,
            created_by, assigned_to, reporter_id, handled_by, spotted_by,
            verified_by, watched_by, position, story_points, start_date,
            due_date, is_locked, completed_late, completed_at
        FROM public.cards
        WHERE board_id = v_board.id
    ) c;

    -- Return sanitized team roster (explicitly excluding private emails)
    SELECT COALESCE(jsonb_agg(row_to_json(m)), '[]'::jsonb)
    INTO v_members
    FROM (
        SELECT
            bm.id,
            bm.board_id,
            bm.user_id,
            CASE WHEN bm.user_id = v_board.created_by THEN 'owner' ELSE bm.role END AS role,
            COALESCE(NULLIF(TRIM(p.display_name), ''), 'Team Member') AS display_name,
            COALESCE(p.role_title, 'Engineer') AS role_title,
            bm.joined_at
        FROM public.board_members bm
        LEFT JOIN public.profiles p ON p.id = bm.user_id
        WHERE bm.board_id = v_board.id
        UNION ALL
        SELECT
            ('owner-' || v_board.created_by::text)::text AS id,
            v_board.id AS board_id,
            v_board.created_by AS user_id,
            'owner' AS role,
            COALESCE(v_owner_name, 'Project Owner') AS display_name,
            COALESCE(op.role_title, 'Project Owner') AS role_title,
            v_board.created_at AS joined_at
        FROM public.profiles op
        WHERE op.id = v_board.created_by
          AND NOT EXISTS (
              SELECT 1 FROM public.board_members bm2
              WHERE bm2.board_id = v_board.id AND bm2.user_id = v_board.created_by
          )
    ) m;

    SELECT COALESCE(jsonb_agg(row_to_json(a) ORDER BY a.created_at DESC), '[]'::jsonb)
    INTO v_activities
    FROM (
        SELECT
            ta.id,
            ta.card_id,
            ta.board_id,
            ta.actor_id,
            COALESCE(NULLIF(TRIM(p.display_name), ''), 'Team Member') AS actor_name,
            ta.action_type,
            ta.description,
            ta.created_at
        FROM public.task_activities ta
        LEFT JOIN public.profiles p ON p.id = ta.actor_id
        WHERE ta.board_id = v_board.id
        ORDER BY ta.created_at DESC
        LIMIT 200
    ) a;

    SELECT COALESCE(jsonb_agg(row_to_json(r) ORDER BY r.created_at DESC), '[]'::jsonb)
    INTO v_requests
    FROM (
        SELECT
            cr.id,
            cr.board_id,
            cr.requester_name,
            cr.request_type,
            cr.priority,
            cr.title,
            cr.description,
            cr.status,
            cr.admin_response,
            p.display_name AS reviewer_name,
            cr.converted_card_id,
            cr.created_at,
            cr.reviewed_at
        FROM public.client_requests cr
        LEFT JOIN public.profiles p ON p.id = cr.reviewed_by
        WHERE cr.board_id = v_board.id
        ORDER BY cr.created_at DESC
    ) r;

    RETURN jsonb_build_object(
        'success', true,
        'client_name', v_session.client_name,
        'board', jsonb_build_object(
            'id', v_board.id,
            'name', v_board.name,
            'description', COALESCE(v_board.description, ''),
            'project_key', COALESCE(v_board.project_key, 'PRJ'),
            'created_by', v_board.created_by,
            'owner_name', COALESCE(v_owner_name, 'Project Owner'),
            'created_at', v_board.created_at
        ),
        'lists', v_lists,
        'cards', v_cards,
        'members', v_members,
        'activities', v_activities,
        'requests', v_requests
    );
END;
$$;

-- 5. RPC: Submit Client Request (Authenticated by Active Client Token Only)
CREATE OR REPLACE FUNCTION public.submit_client_portal_request(
    token_input TEXT,
    request_type_input TEXT,
    priority_input TEXT,
    title_input TEXT,
    description_input TEXT DEFAULT ''
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_session RECORD;
    v_clean_title TEXT;
    v_clean_type TEXT;
    v_clean_priority TEXT;
    v_inserted_id UUID;
BEGIN
    SELECT * INTO v_session
    FROM public.client_portal_sessions
    WHERE session_token = TRIM(COALESCE(token_input, ''))
      AND is_active = true
    LIMIT 1;

    IF v_session.id IS NULL THEN
        RETURN jsonb_build_object(
            'success', false,
            'message', 'Client session is invalid or revoked.'
        );
    END IF;

    v_clean_title := TRIM(COALESCE(title_input, ''));
    IF LENGTH(v_clean_title) = 0 THEN
        RETURN jsonb_build_object(
            'success', false,
            'message', 'Request title cannot be empty.'
        );
    END IF;

    v_clean_type := LOWER(TRIM(COALESCE(request_type_input, 'feature_request')));
    IF v_clean_type NOT IN ('feature_request', 'scope_change', 'bug_report', 'priority_escalation', 'general_inquiry') THEN
        v_clean_type := 'general_inquiry';
    END IF;

    v_clean_priority := LOWER(TRIM(COALESCE(priority_input, 'medium')));
    IF v_clean_priority NOT IN ('low', 'medium', 'high', 'urgent') THEN
        v_clean_priority := 'medium';
    END IF;

    INSERT INTO public.client_requests (
        board_id, session_id, requester_name, request_type, priority, title, description, status
    )
    VALUES (
        v_session.board_id,
        v_session.id,
        v_session.client_name,
        v_clean_type,
        v_clean_priority,
        v_clean_title,
        TRIM(COALESCE(description_input, '')),
        'pending'
    )
    RETURNING id INTO v_inserted_id;

    RETURN jsonb_build_object('success', true, 'request_id', v_inserted_id);
END;
$$;

GRANT EXECUTE ON FUNCTION public.redeem_client_portal_code(TEXT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_client_portal_snapshot(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.submit_client_portal_request(TEXT, TEXT, TEXT, TEXT, TEXT) TO anon, authenticated;

-- 6. Enable Realtime Publication on Client Requests & Sessions Idempotently
DO $$
DECLARE
    tbl TEXT;
BEGIN
    FOREACH tbl IN ARRAY ARRAY['client_portal_sessions', 'client_requests']
    LOOP
        IF NOT EXISTS (
            SELECT 1
            FROM pg_publication_tables
            WHERE pubname = 'supabase_realtime'
              AND schemaname = 'public'
              AND tablename = tbl
        ) THEN
            EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I', tbl);
        END IF;
    END LOOP;
END $$;
```


---

## 15. Hotfix: Atomic Client Code Redemption & `UNION ALL` UUID/Text Type Fix (Run ONLY this new section)

If `redeem_client_portal_code` succeeded (consuming the invite code) and then `fetch_client_portal_snapshot` failed with `Failed to load client portal data.`, it was caused by PostgreSQL rejecting `UNION ALL` between `board_members.id` (`UUID`) and `'owner-...'` (`TEXT`) inside `fetch_client_portal_snapshot`.

Run **ONLY this Section 15 SQL** in your **Supabase SQL Editor** (100% idempotent):
1. Ensures `created_by`, `is_locked`, `completed_late`, and `completed_at` exist on `public.cards`.
2. Fixes `fetch_client_portal_snapshot` by casting `bm.id::text` cleanly in the `UNION ALL`.
3. Makes `redeem_client_portal_code` fetch and return the initial `snapshot` inside the same transaction *before* returning—so if anything fails, PostgreSQL rolls back and **never burns your single-use invite code**.

```sql
-- ============================================================================
-- SECTION 15: CLIENT SNAPSHOT UUID/TEXT FIX & ATOMIC CODE REDEMPTION
-- ============================================================================

-- 1. Ensure optional card SLA / lock columns exist cleanly
ALTER TABLE public.cards
ADD COLUMN IF NOT EXISTS created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
ADD COLUMN IF NOT EXISTS is_locked BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN IF NOT EXISTS completed_late BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN IF NOT EXISTS completed_at TIMESTAMPTZ;

-- 2. Fix fetch_client_portal_snapshot (cast bm.id::text for UNION ALL compatibility)
CREATE OR REPLACE FUNCTION public.fetch_client_portal_snapshot(token_input TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_session RECORD;
    v_board RECORD;
    v_owner_name TEXT;
    v_lists JSONB;
    v_cards JSONB;
    v_members JSONB;
    v_activities JSONB;
    v_requests JSONB;
BEGIN
    SELECT * INTO v_session
    FROM public.client_portal_sessions
    WHERE session_token = TRIM(COALESCE(token_input, ''))
      AND is_active = true
    LIMIT 1;

    IF v_session.id IS NULL THEN
        RETURN jsonb_build_object(
            'success', false,
            'revoked', true,
            'message', 'This client access pass is invalid or was revoked by a Project Admin.'
        );
    END IF;

    SELECT * INTO v_board FROM public.boards WHERE id = v_session.board_id;
    IF v_board.id IS NULL THEN
        RETURN jsonb_build_object(
            'success', false,
            'revoked', true,
            'message', 'Project workspace no longer exists.'
        );
    END IF;

    UPDATE public.client_portal_sessions
    SET last_seen_at = timezone('utc'::text, now())
    WHERE id = v_session.id;

    SELECT COALESCE(NULLIF(TRIM(display_name), ''), 'Project Owner')
    INTO v_owner_name
    FROM public.profiles
    WHERE id = v_board.created_by;

    SELECT COALESCE(jsonb_agg(row_to_json(l) ORDER BY l.position ASC), '[]'::jsonb)
    INTO v_lists
    FROM (
        SELECT id, board_id, title, position, is_done_stage
        FROM public.lists
        WHERE board_id = v_board.id
    ) l;

    SELECT COALESCE(jsonb_agg(row_to_json(c) ORDER BY c.position ASC), '[]'::jsonb)
    INTO v_cards
    FROM (
        SELECT
            id, board_id, list_id, title, description, issue_type, priority,
            created_by, assigned_to, reporter_id, handled_by, spotted_by,
            verified_by, watched_by, position, story_points, start_date,
            due_date, is_locked, completed_late, completed_at
        FROM public.cards
        WHERE board_id = v_board.id
    ) c;

    -- Cast bm.id::text so UNION ALL matches the synthesized owner TEXT id
    SELECT COALESCE(jsonb_agg(row_to_json(m)), '[]'::jsonb)
    INTO v_members
    FROM (
        SELECT
            bm.id::text AS id,
            bm.board_id,
            bm.user_id,
            CASE WHEN bm.user_id = v_board.created_by THEN 'owner' ELSE bm.role END AS role,
            COALESCE(NULLIF(TRIM(p.display_name), ''), 'Team Member') AS display_name,
            COALESCE(p.role_title, 'Engineer') AS role_title,
            bm.joined_at
        FROM public.board_members bm
        LEFT JOIN public.profiles p ON p.id = bm.user_id
        WHERE bm.board_id = v_board.id
        UNION ALL
        SELECT
            ('owner-' || v_board.created_by::text)::text AS id,
            v_board.id AS board_id,
            v_board.created_by AS user_id,
            'owner' AS role,
            COALESCE(v_owner_name, 'Project Owner') AS display_name,
            COALESCE(op.role_title, 'Project Owner') AS role_title,
            v_board.created_at AS joined_at
        FROM public.profiles op
        WHERE op.id = v_board.created_by
          AND NOT EXISTS (
              SELECT 1 FROM public.board_members bm2
              WHERE bm2.board_id = v_board.id AND bm2.user_id = v_board.created_by
          )
    ) m;

    SELECT COALESCE(jsonb_agg(row_to_json(a) ORDER BY a.created_at DESC), '[]'::jsonb)
    INTO v_activities
    FROM (
        SELECT
            ta.id,
            ta.card_id,
            ta.board_id,
            ta.actor_id,
            COALESCE(NULLIF(TRIM(p.display_name), ''), 'Team Member') AS actor_name,
            ta.action_type,
            ta.description,
            ta.created_at
        FROM public.task_activities ta
        LEFT JOIN public.profiles p ON p.id = ta.actor_id
        WHERE ta.board_id = v_board.id
        ORDER BY ta.created_at DESC
        LIMIT 200
    ) a;

    SELECT COALESCE(jsonb_agg(row_to_json(r) ORDER BY r.created_at DESC), '[]'::jsonb)
    INTO v_requests
    FROM (
        SELECT
            cr.id,
            cr.board_id,
            cr.requester_name,
            cr.request_type,
            cr.priority,
            cr.title,
            cr.description,
            cr.status,
            cr.admin_response,
            p.display_name AS reviewer_name,
            cr.converted_card_id,
            cr.created_at,
            cr.reviewed_at
        FROM public.client_requests cr
        LEFT JOIN public.profiles p ON p.id = cr.reviewed_by
        WHERE cr.board_id = v_board.id
        ORDER BY cr.created_at DESC
    ) r;

    RETURN jsonb_build_object(
        'success', true,
        'client_name', v_session.client_name,
        'board', jsonb_build_object(
            'id', v_board.id,
            'name', v_board.name,
            'description', COALESCE(v_board.description, ''),
            'project_key', COALESCE(v_board.project_key, 'PRJ'),
            'created_by', v_board.created_by,
            'owner_name', COALESCE(v_owner_name, 'Project Owner'),
            'created_at', v_board.created_at
        ),
        'lists', v_lists,
        'cards', v_cards,
        'members', v_members,
        'activities', v_activities,
        'requests', v_requests
    );
END;
$$;

-- 3. Make redeem_client_portal_code atomic (builds snapshot before committing code rotation)
CREATE OR REPLACE FUNCTION public.redeem_client_portal_code(
    code_input TEXT,
    client_name_input TEXT DEFAULT 'Client Watcher'
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_board RECORD;
    v_owner_name TEXT;
    v_clean_name TEXT;
    v_token TEXT;
    v_new_invite_code TEXT;
    v_snapshot JSONB;
BEGIN
    SELECT * INTO v_board
    FROM public.boards
    WHERE UPPER(invite_code) = UPPER(TRIM(COALESCE(code_input, '')))
    LIMIT 1;

    IF v_board.id IS NULL THEN
        RETURN jsonb_build_object(
            'success', false,
            'message', 'Invalid or expired project invite code.'
        );
    END IF;

    IF COALESCE((v_board.rules->>'is_locked')::boolean, false) = true THEN
        RETURN jsonb_build_object(
            'success', false,
            'message', 'This project is currently locked / closed to new viewers.'
        );
    END IF;

    v_clean_name := COALESCE(NULLIF(TRIM(client_name_input), ''), 'Client Watcher');
    v_token := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');

    INSERT INTO public.client_portal_sessions (board_id, client_name, session_token)
    VALUES (v_board.id, v_clean_name, v_token);

    -- Build snapshot in the same transaction; any error rolls back session + invite rotation
    v_snapshot := public.fetch_client_portal_snapshot(v_token);
    IF NOT COALESCE((v_snapshot->>'success')::boolean, false) THEN
        RAISE EXCEPTION 'Failed to build initial client portal snapshot';
    END IF;

    -- Rotate single-use invite code only after snapshot succeeds
    v_new_invite_code := 'SYT-' || upper(substring(replace(gen_random_uuid()::text, '-', '') from 1 for 6));
    UPDATE public.boards
    SET invite_code = v_new_invite_code
    WHERE id = v_board.id;

    SELECT COALESCE(NULLIF(TRIM(display_name), ''), 'Project Owner')
    INTO v_owner_name
    FROM public.profiles
    WHERE id = v_board.created_by;

    RETURN jsonb_build_object(
        'success', true,
        'session_token', v_token,
        'board_id', v_board.id,
        'board_name', v_board.name,
        'board_key', v_board.project_key,
        'owner_name', COALESCE(v_owner_name, 'Project Owner'),
        'client_name', v_clean_name,
        'snapshot', v_snapshot
    );
END;
$$;

GRANT EXECUTE ON FUNCTION public.redeem_client_portal_code(TEXT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fetch_client_portal_snapshot(TEXT) TO anon, authenticated;
```


---

## 16. Client Request Origin Flags, Profile Personalization, Avatars & Task Artifacts (Run ONLY this new section)

Run **ONLY this Section 16 SQL** in your **Supabase SQL Editor** (100% idempotent; keeps Sections 1–15 completely intact):
1. Adds `bio` to `public.profiles` + allows users to update their own profile.
2. Adds `is_client_request` and `client_requester_name` columns to `public.cards`.
3. Creates `public.card_artifacts` with a strict **5-artifact-per-task** and **3 MB** limit + RLS + Realtime.
4. Creates `avatars` (**1 MB**, public read, owner-scoped write) and `task-artifacts` (**3 MB**, private with board-scoped RLS) Storage buckets.
5. Updates `fetch_client_portal_snapshot` to expose `is_client_request`, `client_requester_name`, and member `avatar_url`.

```sql
-- ============================================================================
-- SECTION 16: PROFILE BIO, CLIENT-ORIGIN FLAGS, AVATARS & TASK ARTIFACTS
-- ============================================================================

-- 1. Profile Personalization (Bio + Own-Profile Update Policy)
ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS bio TEXT DEFAULT '';

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile"
ON public.profiles
FOR UPDATE
TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

-- 2. Client-Request Origin Flags on Tasks
ALTER TABLE public.cards
ADD COLUMN IF NOT EXISTS is_client_request BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN IF NOT EXISTS client_requester_name TEXT;

-- 3. Task Artifacts Metadata Table (Strict 3 MB & 5-Artifact-Per-Task Caps)
CREATE TABLE IF NOT EXISTS public.card_artifacts (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    card_id UUID NOT NULL REFERENCES public.cards(id) ON DELETE CASCADE,
    board_id UUID NOT NULL REFERENCES public.boards(id) ON DELETE CASCADE,
    uploaded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    file_name TEXT NOT NULL,
    file_path TEXT NOT NULL UNIQUE,
    file_type TEXT NOT NULL CHECK (file_type IN ('image', 'document')),
    mime_type TEXT NOT NULL,
    file_size_bytes BIGINT NOT NULL CHECK (file_size_bytes > 0 AND file_size_bytes <= 3145728),
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_card_artifacts_card_id ON public.card_artifacts(card_id);

CREATE OR REPLACE FUNCTION public.enforce_max_card_artifacts()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM public.card_artifacts
    WHERE card_id = NEW.card_id;

    IF v_count >= 5 THEN
        RAISE EXCEPTION 'Maximum 5 artifacts per task allowed on free-tier storage.';
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_enforce_max_card_artifacts ON public.card_artifacts;
CREATE TRIGGER trg_enforce_max_card_artifacts
BEFORE INSERT ON public.card_artifacts
FOR EACH ROW
EXECUTE FUNCTION public.enforce_max_card_artifacts();

ALTER TABLE public.card_artifacts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Board members can view card artifacts" ON public.card_artifacts;
CREATE POLICY "Board members can view card artifacts"
ON public.card_artifacts
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.boards b
        WHERE b.id = card_artifacts.board_id AND b.created_by = auth.uid()
    )
    OR EXISTS (
        SELECT 1 FROM public.board_members bm
        WHERE bm.board_id = card_artifacts.board_id AND bm.user_id = auth.uid()
    )
);

DROP POLICY IF EXISTS "Board editors can insert card artifacts" ON public.card_artifacts;
CREATE POLICY "Board editors can insert card artifacts"
ON public.card_artifacts
FOR INSERT
TO authenticated
WITH CHECK (
    uploaded_by = auth.uid()
    AND EXISTS (
        SELECT 1 FROM public.cards c
        WHERE c.id = card_artifacts.card_id
          AND c.board_id = card_artifacts.board_id
          AND COALESCE(c.is_locked, false) = false
    )
    AND (
        EXISTS (
            SELECT 1 FROM public.boards b
            WHERE b.id = card_artifacts.board_id AND b.created_by = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.board_members bm
            WHERE bm.board_id = card_artifacts.board_id
              AND bm.user_id = auth.uid()
              AND bm.role NOT IN ('client', 'viewer')
        )
    )
);

DROP POLICY IF EXISTS "Admins or uploaders can delete card artifacts" ON public.card_artifacts;
CREATE POLICY "Admins or uploaders can delete card artifacts"
ON public.card_artifacts
FOR DELETE
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.cards c
        WHERE c.id = card_artifacts.card_id AND COALESCE(c.is_locked, false) = false
    )
    AND (
        uploaded_by = auth.uid()
        OR EXISTS (
            SELECT 1 FROM public.boards b
            WHERE b.id = card_artifacts.board_id AND b.created_by = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.board_members bm
            WHERE bm.board_id = card_artifacts.board_id
              AND bm.user_id = auth.uid()
              AND bm.role IN ('owner', 'lead')
        )
    )
);

DO $$
BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.card_artifacts;
EXCEPTION WHEN duplicate_object THEN
    NULL;
END $$;

-- 4. Supabase Storage Buckets & Free-Tier Size Limits
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'avatars',
    'avatars',
    true,
    1048576,
    ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO UPDATE
SET public = EXCLUDED.public,
    file_size_limit = EXCLUDED.file_size_limit,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'task-artifacts',
    'task-artifacts',
    false,
    3145728,
    ARRAY[
        'image/jpeg',
        'image/png',
        'image/webp',
        'application/pdf',
        'text/plain',
        'text/markdown',
        'text/csv',
        'application/msword',
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'application/vnd.ms-excel',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
    ]
)
ON CONFLICT (id) DO UPDATE
SET public = EXCLUDED.public,
    file_size_limit = EXCLUDED.file_size_limit,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

-- Storage RLS for avatars bucket (folder[1] = user_id)
DROP POLICY IF EXISTS "Avatars public read" ON storage.objects;
CREATE POLICY "Avatars public read"
ON storage.objects FOR SELECT
USING (bucket_id = 'avatars');

DROP POLICY IF EXISTS "Avatars owner insert" ON storage.objects;
CREATE POLICY "Avatars owner insert"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
);

DROP POLICY IF EXISTS "Avatars owner update" ON storage.objects;
CREATE POLICY "Avatars owner update"
ON storage.objects FOR UPDATE
TO authenticated
USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
)
WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
);

DROP POLICY IF EXISTS "Avatars owner delete" ON storage.objects;
CREATE POLICY "Avatars owner delete"
ON storage.objects FOR DELETE
TO authenticated
USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = auth.uid()::text
);

-- Storage RLS for private task-artifacts bucket (folder[1] = board_id)
DROP POLICY IF EXISTS "Task artifacts board member read" ON storage.objects;
CREATE POLICY "Task artifacts board member read"
ON storage.objects FOR SELECT
TO authenticated
USING (
    bucket_id = 'task-artifacts'
    AND (
        EXISTS (
            SELECT 1 FROM public.boards b
            WHERE b.id::text = (storage.foldername(name))[1]
              AND b.created_by = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.board_members bm
            WHERE bm.board_id::text = (storage.foldername(name))[1]
              AND bm.user_id = auth.uid()
        )
    )
);

DROP POLICY IF EXISTS "Task artifacts board member insert" ON storage.objects;
CREATE POLICY "Task artifacts board member insert"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'task-artifacts'
    AND (
        EXISTS (
            SELECT 1 FROM public.boards b
            WHERE b.id::text = (storage.foldername(name))[1]
              AND b.created_by = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.board_members bm
            WHERE bm.board_id::text = (storage.foldername(name))[1]
              AND bm.user_id = auth.uid()
              AND bm.role NOT IN ('client', 'viewer')
        )
    )
);

DROP POLICY IF EXISTS "Task artifacts board member delete" ON storage.objects;
CREATE POLICY "Task artifacts board member delete"
ON storage.objects FOR DELETE
TO authenticated
USING (
    bucket_id = 'task-artifacts'
    AND (
        owner = auth.uid()
        OR EXISTS (
            SELECT 1 FROM public.boards b
            WHERE b.id::text = (storage.foldername(name))[1]
              AND b.created_by = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.board_members bm
            WHERE bm.board_id::text = (storage.foldername(name))[1]
              AND bm.user_id = auth.uid()
              AND bm.role IN ('owner', 'lead')
        )
    )
);

-- 5. Update Client Portal Snapshot RPC to include client-origin flags & avatars
CREATE OR REPLACE FUNCTION public.fetch_client_portal_snapshot(token_input TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_session RECORD;
    v_board RECORD;
    v_owner_name TEXT;
    v_lists JSONB;
    v_cards JSONB;
    v_members JSONB;
    v_activities JSONB;
    v_requests JSONB;
BEGIN
    SELECT * INTO v_session
    FROM public.client_portal_sessions
    WHERE session_token = TRIM(COALESCE(token_input, ''))
      AND is_active = true
    LIMIT 1;

    IF v_session.id IS NULL THEN
        RETURN jsonb_build_object(
            'success', false,
            'revoked', true,
            'message', 'This client access pass is invalid or was revoked by a Project Admin.'
        );
    END IF;

    SELECT * INTO v_board FROM public.boards WHERE id = v_session.board_id;
    IF v_board.id IS NULL THEN
        RETURN jsonb_build_object(
            'success', false,
            'revoked', true,
            'message', 'Project workspace no longer exists.'
        );
    END IF;

    UPDATE public.client_portal_sessions
    SET last_seen_at = timezone('utc'::text, now())
    WHERE id = v_session.id;

    SELECT COALESCE(NULLIF(TRIM(display_name), ''), 'Project Owner')
    INTO v_owner_name
    FROM public.profiles
    WHERE id = v_board.created_by;

    SELECT COALESCE(jsonb_agg(row_to_json(l) ORDER BY l.position ASC), '[]'::jsonb)
    INTO v_lists
    FROM (
        SELECT id, board_id, title, position, is_done_stage
        FROM public.lists
        WHERE board_id = v_board.id
    ) l;

    SELECT COALESCE(jsonb_agg(row_to_json(c) ORDER BY c.position ASC), '[]'::jsonb)
    INTO v_cards
    FROM (
        SELECT
            id, board_id, list_id, title, description, issue_type, priority,
            created_by, assigned_to, reporter_id, handled_by, spotted_by,
            verified_by, watched_by, position, story_points, start_date,
            due_date, is_locked, completed_late, completed_at,
            COALESCE(is_client_request, false) AS is_client_request,
            client_requester_name
        FROM public.cards
        WHERE board_id = v_board.id
    ) c;

    SELECT COALESCE(jsonb_agg(row_to_json(m)), '[]'::jsonb)
    INTO v_members
    FROM (
        SELECT
            bm.id::text AS id,
            bm.board_id,
            bm.user_id,
            CASE WHEN bm.user_id = v_board.created_by THEN 'owner' ELSE bm.role END AS role,
            COALESCE(NULLIF(TRIM(p.display_name), ''), 'Team Member') AS display_name,
            COALESCE(p.role_title, 'Engineer') AS role_title,
            p.avatar_url,
            bm.joined_at
        FROM public.board_members bm
        LEFT JOIN public.profiles p ON p.id = bm.user_id
        WHERE bm.board_id = v_board.id
        UNION ALL
        SELECT
            ('owner-' || v_board.created_by::text)::text AS id,
            v_board.id AS board_id,
            v_board.created_by AS user_id,
            'owner' AS role,
            COALESCE(v_owner_name, 'Project Owner') AS display_name,
            COALESCE(op.role_title, 'Project Owner') AS role_title,
            op.avatar_url,
            v_board.created_at AS joined_at
        FROM public.profiles op
        WHERE op.id = v_board.created_by
          AND NOT EXISTS (
              SELECT 1 FROM public.board_members bm2
              WHERE bm2.board_id = v_board.id AND bm2.user_id = v_board.created_by
          )
    ) m;

    SELECT COALESCE(jsonb_agg(row_to_json(a) ORDER BY a.created_at DESC), '[]'::jsonb)
    INTO v_activities
    FROM (
        SELECT
            ta.id,
            ta.card_id,
            ta.board_id,
            ta.actor_id,
            COALESCE(NULLIF(TRIM(p.display_name), ''), 'Team Member') AS actor_name,
            ta.action_type,
            ta.description,
            ta.created_at
        FROM public.task_activities ta
        LEFT JOIN public.profiles p ON p.id = ta.actor_id
        WHERE ta.board_id = v_board.id
        ORDER BY ta.created_at DESC
        LIMIT 200
    ) a;

    SELECT COALESCE(jsonb_agg(row_to_json(r) ORDER BY r.created_at DESC), '[]'::jsonb)
    INTO v_requests
    FROM (
        SELECT
            cr.id,
            cr.board_id,
            cr.requester_name,
            cr.request_type,
            cr.priority,
            cr.title,
            cr.description,
            cr.status,
            cr.admin_response,
            p.display_name AS reviewer_name,
            cr.converted_card_id,
            cr.created_at,
            cr.reviewed_at
        FROM public.client_requests cr
        LEFT JOIN public.profiles p ON p.id = cr.reviewed_by
        WHERE cr.board_id = v_board.id
        ORDER BY cr.created_at DESC
    ) r;

    RETURN jsonb_build_object(
        'success', true,
        'client_name', v_session.client_name,
        'board', jsonb_build_object(
            'id', v_board.id,
            'name', v_board.name,
            'description', COALESCE(v_board.description, ''),
            'project_key', COALESCE(v_board.project_key, 'PRJ'),
            'created_by', v_board.created_by,
            'owner_name', COALESCE(v_owner_name, 'Project Owner'),
            'created_at', v_board.created_at
        ),
        'lists', v_lists,
        'cards', v_cards,
        'members', v_members,
        'activities', v_activities,
        'requests', v_requests
    );
END;
$$;

GRANT EXECUTE ON FUNCTION public.fetch_client_portal_snapshot(TEXT) TO anon, authenticated;
```