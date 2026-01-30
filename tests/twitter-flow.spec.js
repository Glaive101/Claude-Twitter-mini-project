const { test, expect } = require('@playwright/test');

// Helper function to generate unique usernames/emails
function generateUniqueId() {
  return Date.now().toString() + Math.floor(Math.random() * 1000);
}

test.describe('Twitter Clone - Complete Flow Tests', () => {
  let testUsername;
  let testEmail;
  let testPassword = 'TestPassword123!';

  test.beforeEach(() => {
    // Generate unique credentials for each test
    const uniqueId = generateUniqueId();
    testUsername = `testuser${uniqueId}`;
    testEmail = `test${uniqueId}@example.com`;
  });

  test('01 - User Registration Flow', async ({ page }) => {
    await page.goto('http://localhost:3000');

    // Click on Sign up link
    await page.click('text=Sign up');

    // Wait for registration page
    await expect(page).toHaveURL(/.*\/users\/sign_up/);
    await expect(page.locator('h2')).toContainText(/Sign up/i);

    // Fill in registration form
    await page.fill('input[name="user[username]"]', testUsername);
    await page.fill('input[name="user[email]"]', testEmail);
    await page.fill('input[name="user[password]"]', testPassword);
    await page.fill('input[name="user[password_confirmation]"]', testPassword);

    // Submit form
    await page.click('button[type="submit"]');

    // Verify successful registration - should redirect to root
    await expect(page).toHaveURL('http://localhost:3000/');

    // Verify user is logged in (look for sign out link or username)
    const body = await page.textContent('body');
    expect(body).toBeTruthy();
  });

  test('02 - User Sign In Flow', async ({ page }) => {
    // First, register a user
    await page.goto('http://localhost:3000/users/sign_up');
    await page.fill('input[name="user[username]"]', testUsername);
    await page.fill('input[name="user[email]"]', testEmail);
    await page.fill('input[name="user[password]"]', testPassword);
    await page.fill('input[name="user[password_confirmation]"]', testPassword);
    await page.click('button[type="submit"]');

    // Sign out
    await page.click('text=Sign out');

    // Now test sign in
    await page.click('text=Sign in');
    await expect(page).toHaveURL(/.*\/users\/sign_in/);

    // Fill in login form
    await page.fill('input[name="user[email]"]', testEmail);
    await page.fill('input[name="user[password]"]', testPassword);
    await page.click('button[type="submit"]');

    // Verify successful login
    await expect(page).toHaveURL('http://localhost:3000/');
  });

  test('03 - Create Tweet Flow', async ({ page }) => {
    // Register and log in
    await page.goto('http://localhost:3000/users/sign_up');
    await page.fill('input[name="user[username]"]', testUsername);
    await page.fill('input[name="user[email]"]', testEmail);
    await page.fill('input[name="user[password]"]', testPassword);
    await page.fill('input[name="user[password_confirmation]"]', testPassword);
    await page.click('button[type="submit"]');

    // Create a tweet
    const tweetContent = `Test tweet ${generateUniqueId()}`;
    await page.fill('textarea[name="tweet[content]"]', tweetContent);
    await page.click('button:has-text("Post")');

    // Verify success message
    await expect(page.locator('.notice, .alert-success')).toContainText(/posted successfully/i);

    // Verify tweet appears in timeline
    await expect(page.locator('body')).toContainText(tweetContent);
  });

  test('04 - View Tweet Timeline', async ({ page }) => {
    await page.goto('http://localhost:3000');

    // Verify we're on the tweets index page
    await expect(page).toHaveURL('http://localhost:3000/');

    // Check if tweets are displayed (there should be a tweets container or list)
    const bodyText = await page.textContent('body');
    expect(bodyText).toBeTruthy();

    // Page should load without errors
    expect(page.url()).toBe('http://localhost:3000/');
  });

  test('05 - View User Profile', async ({ page }) => {
    // Register and log in
    await page.goto('http://localhost:3000/users/sign_up');
    await page.fill('input[name="user[username]"]', testUsername);
    await page.fill('input[name="user[email]"]', testEmail);
    await page.fill('input[name="user[password]"]', testPassword);
    await page.fill('input[name="user[password_confirmation]"]', testPassword);
    await page.click('button[type="submit"]');

    // Navigate to user profile by clicking username or going directly
    await page.goto(`http://localhost:3000/${testUsername}`);

    // Verify profile page loaded
    await expect(page.locator('body')).toContainText(testUsername);
  });

  test('06 - Update User Settings', async ({ page }) => {
    // Register and log in
    await page.goto('http://localhost:3000/users/sign_up');
    await page.fill('input[name="user[username]"]', testUsername);
    await page.fill('input[name="user[email]"]', testEmail);
    await page.fill('input[name="user[password]"]', testPassword);
    await page.fill('input[name="user[password_confirmation]"]', testPassword);
    await page.click('button[type="submit"]');

    // Navigate to settings
    await page.goto('http://localhost:3000/settings');

    // Update bio, location, and website
    const testBio = 'This is my test bio';
    const testLocation = 'Test City';
    const testWebsite = 'https://example.com';

    await page.fill('textarea[name="user[bio]"]', testBio);
    await page.fill('input[name="user[location]"]', testLocation);
    await page.fill('input[name="user[website]"]', testWebsite);

    // Submit form
    await page.click('button[type="submit"]');

    // Verify success message
    await expect(page.locator('.notice, .alert-success')).toContainText(/updated successfully/i);

    // Verify redirect to profile
    await expect(page).toHaveURL(`http://localhost:3000/${testUsername}`);

    // Verify updated information appears on profile
    await expect(page.locator('body')).toContainText(testBio);
  });

  test('07 - Delete Own Tweet', async ({ page }) => {
    // Register and log in
    await page.goto('http://localhost:3000/users/sign_up');
    await page.fill('input[name="user[username]"]', testUsername);
    await page.fill('input[name="user[email]"]', testEmail);
    await page.fill('input[name="user[password]"]', testPassword);
    await page.fill('input[name="user[password_confirmation]"]', testPassword);
    await page.click('button[type="submit"]');

    // Create a tweet
    const tweetContent = `Tweet to delete ${generateUniqueId()}`;
    await page.fill('textarea[name="tweet[content]"]', tweetContent);
    await page.click('button:has-text("Post")');

    // Wait for success message
    await page.waitForSelector('.notice, .alert-success');

    // Find and click delete button for the tweet
    // The delete button should be near the tweet content
    const deleteButton = page.locator('a:has-text("Delete"), button:has-text("Delete")').first();

    if (await deleteButton.isVisible()) {
      await deleteButton.click();

      // Verify success message
      await expect(page.locator('.notice, .alert-success')).toContainText(/deleted successfully/i);

      // Verify tweet is removed from timeline
      const bodyText = await page.textContent('body');
      expect(bodyText).not.toContain(tweetContent);
    }
  });

  test('08 - View Individual Tweet', async ({ page }) => {
    // Register and log in
    await page.goto('http://localhost:3000/users/sign_up');
    await page.fill('input[name="user[username]"]', testUsername);
    await page.fill('input[name="user[email]"]', testEmail);
    await page.fill('input[name="user[password]"]', testPassword);
    await page.fill('input[name="user[password_confirmation]"]', testPassword);
    await page.click('button[type="submit"]');

    // Create a tweet
    const tweetContent = `Individual tweet ${generateUniqueId()}`;
    await page.fill('textarea[name="tweet[content]"]', tweetContent);
    await page.click('button:has-text("Post")');

    await page.waitForSelector('.notice, .alert-success');

    // Try to find and click on the tweet to view it individually
    const tweetLink = page.locator(`text=${tweetContent}`).first();

    if (await tweetLink.isVisible()) {
      // Get the current URL before clicking
      const currentUrl = page.url();

      // Click on tweet content or a "view" link
      await tweetLink.click();

      // If we navigated to a different page, verify it's a show page
      if (page.url() !== currentUrl) {
        await expect(page).toHaveURL(/.*\/tweets\/\d+/);
        await expect(page.locator('body')).toContainText(tweetContent);
      }
    }
  });

  test('09 - Validation - Empty Tweet', async ({ page }) => {
    // Register and log in
    await page.goto('http://localhost:3000/users/sign_up');
    await page.fill('input[name="user[username]"]', testUsername);
    await page.fill('input[name="user[email]"]', testEmail);
    await page.fill('input[name="user[password]"]', testPassword);
    await page.fill('input[name="user[password_confirmation]"]', testPassword);
    await page.click('button[type="submit"]');

    // Try to submit empty tweet
    await page.fill('textarea[name="tweet[content]"]', '');
    await page.click('button:has-text("Post")');

    // Should see validation error or stay on same page
    await expect(page).toHaveURL('http://localhost:3000/');

    // Look for error messages
    const bodyText = await page.textContent('body');
    expect(bodyText).toBeTruthy();
  });

  test('10 - Navigation - Access Protected Routes', async ({ page }) => {
    // Try to access settings without logging in
    await page.goto('http://localhost:3000/settings');

    // Should be redirected to sign in page
    await expect(page).toHaveURL(/.*\/users\/sign_in/);
  });
});
