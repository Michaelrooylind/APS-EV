# APS EV Product Admin – setup

## What is included
- `admin.html`: password login and product add/edit/delete dashboard.
- `supabase-config.js`: public Supabase project URL and anon key placeholders.
- `supabase-schema.sql`: products table, admin allow-list, row-level security policies, and the current 12 products.
- `index.html`: public store reads active products from Supabase when configured; its built-in product list remains as a fallback.

## Step 1 – Create a Supabase project
1. Open https://supabase.com/ and sign in.
2. Create a new project named `aps-ev-store`.
3. Save the database password somewhere private.
4. Wait until the project is ready.

## Step 2 – Create the database
1. In Supabase, open **SQL Editor** → **New query**.
2. Open this repository's `supabase-schema.sql`, copy all its contents and paste into SQL Editor.
3. Click **Run**. This creates the products table and loads the existing 12 products.
4. Do not disable Row Level Security.

## Step 3 – Create your admin login
1. In Supabase, open **Authentication** → **Users** → **Add user**.
2. Create your own email and a strong password. Confirm the user if the dashboard offers that option.
3. Copy your exact email address.
4. In SQL Editor, run this query after replacing the email:
   `insert into public.admin_users (user_id) select id from auth.users where email = 'YOUR_ADMIN_EMAIL';`
5. Only users added to `admin_users` can create, edit or delete products. Never share your admin password.

## Step 4 – Connect the website
1. In Supabase open **Project Settings** → **API** (or **API Keys**).
2. Copy the **Project URL** and the **anon/public** key (sometimes labelled publishable key).
3. In GitHub, open `supabase-config.js` and replace both placeholders.
4. Use the anon/public key only. **Never** use the service_role/secret key in website files.
5. Commit the change. Vercel will redeploy the website.

## Step 5 – Use the admin page
- Open `https://apsevsolutions.vercel.app/admin.html`.
- Sign in with the admin email and password.
- Add a product, change a price, set availability, or edit/delete a product.
- Open the public Shop page to see active product updates.

## Important notes
- The dashboard currently accepts an image URL; image file uploads can be added later with Supabase Storage.
- The current checkout still uses the product data shown in the cart. Test a small product/price update before taking real orders.
- Keep `supabase-config.js` public-key-only. Database security is enforced by the SQL Row Level Security policies.
