# Neon Database Setup Guide

This directory contains the database schema and instructions for running **First Choice Roofing Services** on **Neon Database** (serverless PostgreSQL).

## Setup Instructions

1. **Create a Neon Project**:
   - Go to [Neon Console](https://console.neon.tech) and create a new project.
   - Copy your PostgreSQL connection string (e.g. `postgres://neondb_owner:...@ep-xyz.us-east-2.aws.neon.tech/neondb?sslmode=require`).

2. **Configure Environment Variables**:
   - In `backend/.env`, set:
     ```env
     DATABASE_URL=postgres://neondb_owner:...@ep-xyz.us-east-2.aws.neon.tech/neondb?sslmode=require
     ```

3. **Apply Database Schema & Migrate Tables**:
   - Run the migration command inside `backend/`:
     ```bash
     npm run db:migrate
     ```
   - Alternatively, open the **SQL Editor** in your Neon console, copy [`database/schema.sql`](schema.sql) and execute it.

4. **Seed Initial Admin User**:
   - Run the admin seed command inside `backend/`:
     ```bash
     npm run seed:admin admin@firstchoiceroofingservice.com YourSecurePassword123!
     ```
