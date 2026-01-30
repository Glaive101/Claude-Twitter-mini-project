const { test, expect } = require('@playwright/test');

// Configure with longer timeouts and no sandbox for WSL/root
test.use({
  launchOptions: {
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage']
  },
  actionTimeout: 10000,
  navigationTimeout: 10000
});

test.describe('Phase 4: Quick Verification Tests', () => {
  const baseURL = 'http://localhost:3000';

  function generateUniqueId() {
    const shortId = Math.floor(Math.random() * 90000) + 10000;
    return shortId.toString();
  }

  test('1. Basic: Hashtags are linkified in tweets', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `hash${id}`,
      email: `hash${id}@example.com`,
      password: 'password123'
    };

    // Register user
    console.log('Navigating to signup page...');
    await page.goto(`${baseURL}/users/sign_up`, { waitUntil: 'domcontentloaded' });

    console.log('Filling registration form...');
    await page.fill('input[name="user[username]"]', user.username);
    await page.fill('input[name="user[email]"]', user.email);
    await page.fill('input[name="user[password]"]', user.password);
    await page.fill('input[name="user[password_confirmation]"]', user.password);

    console.log('Submitting registration...');
    await page.click('input[type="submit"]');

    // Wait for redirect to homepage
    await page.waitForURL(baseURL + '/', { timeout: 10000 });
    console.log('Registration successful!');

    // Post a tweet with hashtag
    console.log('Posting tweet with hashtag...');
    const textarea = page.locator('textarea[name="tweet[content]"]');
    await textarea.fill(`Testing #ruby hashtag!`);

    // Trigger input event to enable submit button
    await textarea.dispatchEvent('input');
    await page.waitForTimeout(500); // Wait for JS to process

    const submitButton = page.locator('input[type="submit"][value="CHIRP"]');
    await submitButton.click();

    // Wait for page to reload with tweet
    await page.waitForTimeout(2000);
    console.log('Tweet posted!');

    // Verify hashtag is linkified
    const hashtagLink = page.locator('.hashtag-link:has-text("#ruby")');
    const count = await hashtagLink.count();
    console.log(`Found ${count} hashtag links`);

    expect(count).toBeGreaterThan(0);
    console.log('✓ Test passed: Hashtag is linkified!');
  });

  test('2. Basic: Hashtag page navigation works', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `nav${id}`,
      email: `nav${id}@example.com`,
      password: 'password123'
    };

    // Register and login
    await page.goto(`${baseURL}/users/sign_up`, { waitUntil: 'domcontentloaded' });
    await page.fill('input[name="user[username]"]', user.username);
    await page.fill('input[name="user[email]"]', user.email);
    await page.fill('input[name="user[password]"]', user.password);
    await page.fill('input[name="user[password_confirmation]"]', user.password);
    await page.click('input[type="submit"]');
    await page.waitForURL(baseURL + '/');

    // Post tweet with unique hashtag
    const uniqueTag = `tag${id}`;
    const textarea = page.locator('textarea[name="tweet[content]"]');
    await textarea.fill(`My tweet #${uniqueTag}`);
    await textarea.dispatchEvent('input');
    await page.waitForTimeout(500);
    await page.locator('input[type="submit"][value="CHIRP"]').click();
    await page.waitForTimeout(2000);

    // Click hashtag
    console.log(`Clicking on #${uniqueTag}...`);
    await page.locator(`.hashtag-link:has-text("#${uniqueTag}")`).click();

    // Verify navigation
    await expect(page).toHaveURL(`${baseURL}/hashtags/${uniqueTag}`);
    console.log('✓ Test passed: Hashtag navigation works!');
  });

  test('3. Basic: Mentions are linkified in tweets', async ({ page, context }) => {
    const id = generateUniqueId();
    const user1 = {
      username: `mention${id}`,
      email: `mention${id}@example.com`,
      password: 'password123'
    };
    const user2 = {
      username: `target${id}`,
      email: `target${id}@example.com`,
      password: 'password123'
    };

    // Create user 1
    await page.goto(`${baseURL}/users/sign_up`, { waitUntil: 'domcontentloaded' });
    await page.fill('input[name="user[username]"]', user1.username);
    await page.fill('input[name="user[email]"]', user1.email);
    await page.fill('input[name="user[password]"]', user1.password);
    await page.fill('input[name="user[password_confirmation]"]', user1.password);
    await page.click('input[type="submit"]');
    await page.waitForURL(baseURL + '/');

    // Create user 2 in new page
    const page2 = await context.newPage();
    await page2.goto(`${baseURL}/users/sign_up`, { waitUntil: 'domcontentloaded' });
    await page2.fill('input[name="user[username]"]', user2.username);
    await page2.fill('input[name="user[email]"]', user2.email);
    await page2.fill('input[name="user[password]"]', user2.password);
    await page2.fill('input[name="user[password_confirmation]"]', user2.password);
    await page2.click('input[type="submit"]');
    await page2.close();

    // User 1 posts tweet with mention
    const textarea = page.locator('textarea[name="tweet[content]"]');
    await textarea.fill(`Hey @${user2.username} check this!`);
    await textarea.dispatchEvent('input');
    await page.waitForTimeout(500);
    await page.locator('input[type="submit"][value="CHIRP"]').click();
    await page.waitForTimeout(2000);

    // Verify mention is linkified
    const mentionLink = page.locator('.mention-link');
    const count = await mentionLink.count();
    console.log(`Found ${count} mention links`);

    expect(count).toBeGreaterThan(0);
    console.log('✓ Test passed: Mention is linkified!');
  });

  test('4. Basic: Combined hashtags and mentions work', async ({ page, context }) => {
    const id = generateUniqueId();
    const user1 = {
      username: `combo${id}`,
      email: `combo${id}@example.com`,
      password: 'password123'
    };
    const user2 = {
      username: `combouser${id}`,
      email: `combouser${id}@example.com`,
      password: 'password123'
    };

    // Create both users
    await page.goto(`${baseURL}/users/sign_up`, { waitUntil: 'domcontentloaded' });
    await page.fill('input[name="user[username]"]', user1.username);
    await page.fill('input[name="user[email]"]', user1.email);
    await page.fill('input[name="user[password]"]', user1.password);
    await page.fill('input[name="user[password_confirmation]"]', user1.password);
    await page.click('input[type="submit"]');
    await page.waitForURL(baseURL + '/');

    const page2 = await context.newPage();
    await page2.goto(`${baseURL}/users/sign_up`, { waitUntil: 'domcontentloaded' });
    await page2.fill('input[name="user[username]"]', user2.username);
    await page2.fill('input[name="user[email]"]', user2.email);
    await page2.fill('input[name="user[password]"]', user2.password);
    await page2.fill('input[name="user[password_confirmation]"]', user2.password);
    await page2.click('input[type="submit"]');
    await page2.close();

    // Post tweet with both
    const textarea = page.locator('textarea[name="tweet[content]"]');
    await textarea.fill(`@${user2.username} loves #ruby and #rails!`);
    await textarea.dispatchEvent('input');
    await page.waitForTimeout(500);
    await page.locator('input[type="submit"][value="CHIRP"]').click();
    await page.waitForTimeout(2000);

    // Verify both types are linkified
    const hashtagCount = await page.locator('.hashtag-link').count();
    const mentionCount = await page.locator('.mention-link').count();

    console.log(`Found ${hashtagCount} hashtags, ${mentionCount} mentions`);
    expect(hashtagCount).toBe(2);
    expect(mentionCount).toBe(1);
    console.log('✓ Test passed: Combined hashtags and mentions work!');
  });

  test('5. Edge case: Number-only hashtags are NOT linkified', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `num${id}`,
      email: `num${id}@example.com`,
      password: 'password123'
    };

    await page.goto(`${baseURL}/users/sign_up`, { waitUntil: 'domcontentloaded' });
    await page.fill('input[name="user[username]"]', user.username);
    await page.fill('input[name="user[email]"]', user.email);
    await page.fill('input[name="user[password]"]', user.password);
    await page.fill('input[name="user[password_confirmation]"]', user.password);
    await page.click('input[type="submit"]');
    await page.waitForURL(baseURL + '/');

    // Post tweet with number-only and alphanumeric hashtags
    const textarea = page.locator('textarea[name="tweet[content]"]');
    await textarea.fill(`Testing #100 vs #web3 hashtags`);
    await textarea.dispatchEvent('input');
    await page.waitForTimeout(500);
    await page.locator('input[type="submit"][value="CHIRP"]').click();
    await page.waitForTimeout(2000);

    // Check that #100 is NOT linkified
    const number100 = await page.locator('.hashtag-link:has-text("#100")').count();
    expect(number100).toBe(0);

    // Check that #web3 IS linkified
    const web3 = await page.locator('.hashtag-link:has-text("#web3")').count();
    expect(web3).toBeGreaterThan(0);

    console.log('✓ Test passed: Number-only hashtags correctly NOT linkified!');
  });
});
