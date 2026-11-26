# Frontend Deployment (Next.js on AWS Amplify)

**Status:** Implemented in `amplify.yml` and `.github/workflows/frontend-deploy.yml` | **Pending `frontend/` Next.js app & Amplify App ID**.

## Configuration
- **Platform:** AWS Amplify Hosting (`amplify.yml`, `appRoot: frontend`).
- **Branches:** `develop` -> dev, `staging` -> staging, `main` -> production (protected).
- **Security:** Only `NEXT_PUBLIC_*` variables safe for browser exposure may be configured in Amplify environment variables. No backend secrets or AWS credentials are permitted in frontend builds.
- **CI:** `.github/workflows/ci-frontend.yml` runs TypeScript, ESLint, unit tests, and `npm run build` on PRs.
