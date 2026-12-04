# Freight Shared

A shared freight board for trucks running between sites: load a truck at one site, check items off (received / short / damaged) at the other, and message about each load.

Live at **https://9h2c8tksrk-lgtm.github.io/FREIGHT-SHARED/** (GitHub Pages, from `main`, root folder).

## How it works

- `index.html` is the whole app: one page, no build step.
- Data, sign-in and live updates come from Supabase (tables starting with `fs_`). Schema: `supabase/schema.sql`.
- People sign in with email + password (accounts created in Supabase → Authentication → Users → Add user, with Auto Confirm ticked), or with an emailed link once email sending works. Only emails on the approved list (`fs_members`) can see or change trucks.

## Approving people

In the Supabase dashboard, SQL Editor, run (emails in lower case):

```sql
insert into public.fs_members (email) values ('someone@example.com'), ('another@example.com');
```

To remove someone: `delete from public.fs_members where email = 'someone@example.com';`

## One-time Supabase setting

Authentication → URL Configuration: set **Site URL** to `https://9h2c8tksrk-lgtm.github.io/FREIGHT-SHARED/` and add the same address under **Redirect URLs**. Without this, sign-in links send people to the wrong address.
