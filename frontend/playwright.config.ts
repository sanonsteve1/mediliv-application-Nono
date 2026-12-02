import { defineConfig, devices } from '@playwright/test';

/**
 * Robot E2E SBEE - frontend :4300 + backend :8070.
 *
 * Mode visible lent : E2E_HEADED=1 (npm run e2e:metier)
 *   - navigateur ouvert
 *   - slowMo élevé pour laisser le temps de voir chaque action
 */
const headed = process.env.E2E_HEADED === '1' || process.env.E2E_HEADED === 'true';
const slowMo = headed ? Number(process.env.E2E_SLOW_MO || 700) : 0;

export default defineConfig({
	testDir: './e2e',
	fullyParallel: false,
	forbidOnly: !!process.env.CI,
	retries: process.env.CI ? 1 : 0,
	workers: 1,
	reporter: [['list'], ['html', { open: 'never' }]],
	timeout: headed ? 900_000 : 300_000,
	expect: { timeout: 30_000 },
	use: {
		baseURL: process.env.E2E_BASE_URL || 'http://localhost:4300',
		trace: 'retain-on-failure',
		screenshot: 'only-on-failure',
		video: 'retain-on-failure',
		locale: 'fr-FR',
		actionTimeout: 30_000,
		navigationTimeout: 60_000,
		headless: !headed,
		launchOptions: {
			slowMo,
			devtools: false
		},
		viewport: { width: 1440, height: 900 }
	},
	projects: [
		{
			name: 'chromium',
			use: { ...devices['Desktop Chrome'], viewport: { width: 1440, height: 900 } }
		}
	]
});
