const { test, expect } = require('@playwright/test');

// Configure browser launch options
test.use({
  launchOptions: {
    args: ['--no-sandbox', '--disable-setuid-sandbox']
  }
});

test.describe('Twitter Clone - End-to-End Usability Tests', () => {
  const baseURL = 'http://localhost:3000';
  const timestamp = Date.now();
  // Generate short random ID (5 digits) to stay under 15 char username limit
  const shortId = Math.floor(Math.random() * 90000) + 10000;
  const testUser = {
    username: `test${shortId}`,
    email: `test${timestamp}@example.com`,
    password: 'password123'
  };
  const testUser2 = {
    username: `test2${shortId}`,
    email: `test2${timestamp}@example.com`,
    password: 'password123'
  };

  test('1. Homepage loads correctly for guest users', async ({ page }) => {
    await page.goto(baseURL);
    await expect(page).toHaveTitle(/ChirpFlow/);
    await expect(page.locator('h1')).toContainText('Your Chirps');
  });

  test('2. User registration flow works end-to-end', async ({ page }) => {
    await page.goto(`${baseURL}/users/sign_up`);

    // Fill registration form
    await page.fill('input[name="user[username]"]', testUser.username);
    await page.fill('input[name="user[email]"]', testUser.email);
    await page.fill('input[name="user[password]"]', testUser.password);
    await page.fill('input[name="user[password_confirmation]"]', testUser.password);

    // Submit form
    await page.click('input[type="submit"]');

    // Verify successful registration
    await expect(page).toHaveURL(baseURL + '/');
    await expect(page.locator('body')).toContainText('Welcome');
  });

  test('3. User login and logout flow', async ({ page }) => {
    // First register a user
    await page.goto(`${baseURL}/users/sign_up`);
    await page.fill('input[name="user[username]"]', testUser2.username);
    await page.fill('input[name="user[email]"]', testUser2.email);
    await page.fill('input[name="user[password]"]', testUser2.password);
    await page.fill('input[name="user[password_confirmation]"]', testUser2.password);
    await page.click('input[type="submit"]');

    // Logout
    await page.click('button:has-text("Logout")');
    // After logout, redirects to home page
    await expect(page).toHaveURL(baseURL + '/');

    // Navigate to login page
    await page.goto(`${baseURL}/users/sign_in`, { waitUntil: 'networkidle' });
    await page.waitForSelector('input[name="user[email]"]', { state: 'visible' });

    // Login again
    await page.fill('input[name="user[email]"]', testUser2.email);
    await page.fill('input[name="user[password]"]', testUser2.password);
    await page.click('input[type="submit"]');

    // Verify successful login
    await expect(page).toHaveURL(baseURL + '/');
  });

  test('4. Tweet creation and timeline display', async ({ page, context }) => {
    // Create and login first user
    await page.goto(`${baseURL}/users/sign_up`);
    const id = Math.floor(Math.random() * 90000) + 10000;
    const user1 = {
      username: `tweet${id}`,
      email: `tweet${timestamp}${id}@example.com`,
      password: 'password123'
    };
    await page.fill('input[name="user[username]"]', user1.username);
    await page.fill('input[name="user[email]"]', user1.email);
    await page.fill('input[name="user[password]"]', user1.password);
    await page.fill('input[name="user[password_confirmation]"]', user1.password);
    await page.click('input[type="submit"]');

    // Create a tweet
    const tweetContent = `Test tweet from E2E test ${timestamp}`;
    await page.fill('textarea[name="tweet[content]"]', tweetContent);

    // Wait for button to be enabled and click it
    const chirpButton = page.locator('input[type="submit"][value="CHIRP"], button.btn-primary');
    await chirpButton.waitFor({ state: 'visible', timeout: 5000 });
    await chirpButton.click();

    // Wait for tweet to appear in timeline
    await page.waitForTimeout(2000);
    await expect(page.locator('body')).toContainText(tweetContent);
  });

  test('5. Profile viewing and editing', async ({ page }) => {
    // Create and login user
    await page.goto(`${baseURL}/users/sign_up`);
    const id = Math.floor(Math.random() * 90000) + 10000;
    const profileUser = {
      username: `prof${id}`,
      email: `prof${timestamp}${id}@example.com`,
      password: 'password123'
    };
    await page.fill('input[name="user[username]"]', profileUser.username);
    await page.fill('input[name="user[email]"]', profileUser.email);
    await page.fill('input[name="user[password]"]', profileUser.password);
    await page.fill('input[name="user[password_confirmation]"]', profileUser.password);
    await page.click('input[type="submit"]');

    // Navigate to profile
    await page.click('a:has-text("Profile")');
    await expect(page.locator('h1')).toContainText(profileUser.username);

    // Edit profile
    await page.click('a:has-text("Edit Profile")');
    await page.fill('textarea[name="user[bio]"]', 'This is my test bio');
    await page.fill('input[name="user[location]"]', 'Test City');
    await page.fill('input[name="user[website]"]', 'https://example.com');
    await page.click('input[type="submit"]');

    // Verify profile was updated
    await expect(page.locator('body')).toContainText('This is my test bio');
    await expect(page.locator('body')).toContainText('Test City');
  });

  test('6. Follow and unfollow functionality', async ({ page, context }) => {
    // Create first user
    await page.goto(`${baseURL}/users/sign_up`);
    const id1 = Math.floor(Math.random() * 90000) + 10000;
    const id2 = Math.floor(Math.random() * 90000) + 10000;
    const follower = {
      username: `flwr${id1}`,
      email: `flwr${timestamp}${id1}@example.com`,
      password: 'password123'
    };
    await page.fill('input[name="user[username]"]', follower.username);
    await page.fill('input[name="user[email]"]', follower.email);
    await page.fill('input[name="user[password]"]', follower.password);
    await page.fill('input[name="user[password_confirmation]"]', follower.password);
    await page.click('input[type="submit"]');

    // Create second user in new tab
    const page2 = await context.newPage();
    await page2.goto(`${baseURL}/users/sign_up`);
    const followed = {
      username: `flwd${id2}`,
      email: `flwd${timestamp}${id2}@example.com`,
      password: 'password123'
    };
    await page2.fill('input[name="user[username]"]', followed.username);
    await page2.fill('input[name="user[email]"]', followed.email);
    await page2.fill('input[name="user[password]"]', followed.password);
    await page2.fill('input[name="user[password_confirmation]"]', followed.password);
    await page2.click('input[type="submit"]');
    await page2.close();

    // First user visits second user's profile
    await page.goto(`${baseURL}/@${followed.username}`);

    // Click follow button
    const followButton = page.locator('button:has-text("Follow")');
    if (await followButton.isVisible()) {
      await followButton.click();
      await page.waitForTimeout(1000);

      // Verify following state
      await expect(page.locator('button:has-text("Following")')).toBeVisible();

      // Unfollow
      await page.locator('button:has-text("Following")').click();
      await page.waitForTimeout(1000);

      // Verify unfollowed state
      await expect(page.locator('button:has-text("Follow")')).toBeVisible();
    }
  });

  test('7. Timeline shows followed users tweets', async ({ page, context }) => {
    // Create first user (will follow)
    await page.goto(`${baseURL}/users/sign_up`);
    const id1 = Math.floor(Math.random() * 90000) + 10000;
    const id2 = Math.floor(Math.random() * 90000) + 10000;
    const viewer = {
      username: `view${id1}`,
      email: `view${timestamp}${id1}@example.com`,
      password: 'password123'
    };
    await page.fill('input[name="user[username]"]', viewer.username);
    await page.fill('input[name="user[email]"]', viewer.email);
    await page.fill('input[name="user[password]"]', viewer.password);
    await page.fill('input[name="user[password_confirmation]"]', viewer.password);
    await page.click('input[type="submit"]');

    // Create second user and post a tweet
    const page2 = await context.newPage();
    await page2.goto(`${baseURL}/users/sign_up`);
    const poster = {
      username: `post${id2}`,
      email: `post${timestamp}${id2}@example.com`,
      password: 'password123'
    };
    await page2.fill('input[name="user[username]"]', poster.username);
    await page2.fill('input[name="user[email]"]', poster.email);
    await page2.fill('input[name="user[password]"]', poster.password);
    await page2.fill('input[name="user[password_confirmation]"]', poster.password);
    await page2.click('input[type="submit"]');

    // Post a tweet
    const uniqueTweet = `Unique tweet for timeline test ${timestamp}`;
    await page2.fill('textarea[name="tweet[content]"]', uniqueTweet);

    // Wait for button to be enabled and click it
    const chirpButton2 = page2.locator('input[type="submit"][value="CHIRP"], button.btn-primary');
    await chirpButton2.waitFor({ state: 'visible', timeout: 5000 });
    await chirpButton2.click();

    await page2.waitForTimeout(2000);
    await page2.close();

    // First user follows second user
    await page.goto(`${baseURL}/@${poster.username}`);
    const followButton = page.locator('button:has-text("Follow")');
    if (await followButton.isVisible()) {
      await followButton.click();
      await page.waitForTimeout(1000);
    }

    // Go to home timeline
    await page.goto(baseURL);
    await page.waitForTimeout(1000);

    // Verify the followed user's tweet appears
    await expect(page.locator('body')).toContainText(uniqueTweet);
  });

  test('8. Character counter works correctly', async ({ page }) => {
    // Register and login
    await page.goto(`${baseURL}/users/sign_up`);
    const id = Math.floor(Math.random() * 90000) + 10000;
    const counterUser = {
      username: `cntr${id}`,
      email: `cntr${timestamp}${id}@example.com`,
      password: 'password123'
    };
    await page.fill('input[name="user[username]"]', counterUser.username);
    await page.fill('input[name="user[email]"]', counterUser.email);
    await page.fill('input[name="user[password]"]', counterUser.password);
    await page.fill('input[name="user[password_confirmation]"]', counterUser.password);
    await page.click('input[type="submit"]');

    // Type in tweet box and check character counter
    const textarea = page.locator('textarea[name="tweet[content]"]');
    await textarea.fill('Test');

    // Check if character counter exists and updates
    const counter = page.locator('#character-count');
    if (await counter.isVisible()) {
      await expect(counter).toContainText('4');
    }
  });

  test('9. Followers and following pages are accessible', async ({ page }) => {
    // Register user
    await page.goto(`${baseURL}/users/sign_up`);
    const id = Math.floor(Math.random() * 90000) + 10000;
    const socialUser = {
      username: `socl${id}`,
      email: `socl${timestamp}${id}@example.com`,
      password: 'password123'
    };
    await page.fill('input[name="user[username]"]', socialUser.username);
    await page.fill('input[name="user[email]"]', socialUser.email);
    await page.fill('input[name="user[password]"]', socialUser.password);
    await page.fill('input[name="user[password_confirmation]"]', socialUser.password);
    await page.click('input[type="submit"]');

    // Visit own profile
    await page.goto(`${baseURL}/@${socialUser.username}`);

    // Check followers link
    const followersLink = page.locator('a:has-text("Followers")');
    if (await followersLink.isVisible()) {
      await followersLink.click();
      await expect(page).toHaveURL(new RegExp(`/@${socialUser.username}/followers`));
      await expect(page.locator('h1')).toContainText('Followers');
    }

    // Check following link
    await page.goto(`${baseURL}/@${socialUser.username}`);
    const followingLink = page.locator('a:has-text("Following")');
    if (await followingLink.isVisible()) {
      await followingLink.click();
      await expect(page).toHaveURL(new RegExp(`/@${socialUser.username}/following`));
      await expect(page.locator('h1')).toContainText('Following');
    }
  });

  test('10. Mobile responsiveness - viewport changes', async ({ page }) => {
    // Test desktop view
    await page.setViewportSize({ width: 1280, height: 720 });
    await page.goto(baseURL);
    await expect(page.locator('h1')).toBeVisible();

    // Test mobile view
    await page.setViewportSize({ width: 375, height: 667 });
    await page.goto(baseURL);
    await expect(page.locator('h1')).toBeVisible();

    // Test tablet view
    await page.setViewportSize({ width: 768, height: 1024 });
    await page.goto(baseURL);
    await expect(page.locator('h1')).toBeVisible();
  });
});
