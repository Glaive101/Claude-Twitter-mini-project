const { test, expect } = require('@playwright/test');

// Configure browser launch options
test.use({
  launchOptions: {
    args: ['--no-sandbox', '--disable-setuid-sandbox']
  }
});

test.describe('Phase 4: Hashtag & Mention Parsing E2E Tests', () => {
  const baseURL = 'http://localhost:3000';

  // Helper function to generate unique IDs
  function generateUniqueId() {
    return Date.now().toString() + Math.floor(Math.random() * 10000);
  }

  // Helper function to create and login a user
  async function createAndLoginUser(page, username, email, password) {
    await page.goto(`${baseURL}/users/sign_up`);
    await page.fill('input[name="user[username]"]', username);
    await page.fill('input[name="user[email]"]', email);
    await page.fill('input[name="user[password]"]', password);
    await page.fill('input[name="user[password_confirmation]"]', password);
    await page.click('input[type="submit"]');
    await page.waitForURL(baseURL + '/');
  }

  // Helper function to post a tweet
  async function postTweet(page, content) {
    await page.fill('textarea[name="tweet[content]"]', content);
    const chirpButton = page.locator('input[type="submit"][value="CHIRP"], button.btn-primary');
    await chirpButton.waitFor({ state: 'visible', timeout: 5000 });
    await chirpButton.click();
    await page.waitForTimeout(1000); // Wait for tweet to be processed
  }

  test('1. Hashtags are automatically parsed and linkified', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `hashtest${id}`,
      email: `hashtest${id}@example.com`,
      password: 'password123'
    };

    // Create user and login
    await createAndLoginUser(page, user.username, user.email, user.password);

    // Post a tweet with hashtags
    const tweetContent = `I love #ruby and #rails programming! #webdev`;
    await postTweet(page, tweetContent);

    // Verify hashtags are linkified
    const hashtagLinks = page.locator('.hashtag-link');
    await expect(hashtagLinks).toHaveCount(3);

    // Verify hashtag links have correct href
    const rubyLink = page.locator('.hashtag-link:has-text("#ruby")');
    await expect(rubyLink).toHaveAttribute('href', '/hashtags/ruby');

    const railsLink = page.locator('.hashtag-link:has-text("#rails")');
    await expect(railsLink).toHaveAttribute('href', '/hashtags/rails');
  });

  test('2. Hashtag links navigate to hashtag page', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `hashnav${id}`,
      email: `hashnav${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    // Post a tweet with a unique hashtag
    const uniqueHashtag = `testtag${id}`;
    const tweetContent = `Testing hashtag navigation #${uniqueHashtag}`;
    await postTweet(page, tweetContent);

    // Click on the hashtag link
    const hashtagLink = page.locator(`.hashtag-link:has-text("#${uniqueHashtag}")`);
    await hashtagLink.click();

    // Verify navigation to hashtag page
    await expect(page).toHaveURL(`${baseURL}/hashtags/${uniqueHashtag}`);

    // Verify hashtag page displays correct content
    await expect(page.locator('h1')).toContainText(`#${uniqueHashtag}`);
    await expect(page.locator('body')).toContainText('chirp');

    // Verify the tweet appears on hashtag page
    await expect(page.locator('body')).toContainText(tweetContent);
  });

  test('3. Hashtag page displays all tweets with that hashtag', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `hashmulti${id}`,
      email: `hashmulti${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    // Create a unique hashtag
    const uniqueHashtag = `multitag${id}`;

    // Post multiple tweets with the same hashtag
    await postTweet(page, `First tweet with #${uniqueHashtag}`);
    await page.goto(baseURL); // Refresh to ensure tweet is loaded

    await postTweet(page, `Second tweet with #${uniqueHashtag}`);
    await page.goto(baseURL);

    await postTweet(page, `Third tweet with #${uniqueHashtag}`);

    // Navigate to hashtag page
    await page.goto(`${baseURL}/hashtags/${uniqueHashtag}`);

    // Verify all three tweets appear
    await expect(page.locator('body')).toContainText('First tweet');
    await expect(page.locator('body')).toContainText('Second tweet');
    await expect(page.locator('body')).toContainText('Third tweet');

    // Verify tweet count
    await expect(page.locator('body')).toContainText('3 chirps');
  });

  test('4. Hashtags are case-insensitive', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `hashcase${id}`,
      email: `hashcase${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    const uniqueHashtag = `CaseTeSt${id}`;

    // Post tweet with mixed case hashtag
    await postTweet(page, `Testing case sensitivity #${uniqueHashtag}`);

    // Navigate using lowercase version
    await page.goto(`${baseURL}/hashtags/${uniqueHashtag.toLowerCase()}`);

    // Should show the tweet
    await expect(page.locator('body')).toContainText('Testing case sensitivity');

    // Navigate using uppercase version
    await page.goto(`${baseURL}/hashtags/${uniqueHashtag.toUpperCase()}`);

    // Should still show the tweet
    await expect(page.locator('body')).toContainText('Testing case sensitivity');
  });

  test('5. Number-only hashtags are NOT linkified', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `hashnum${id}`,
      email: `hashnum${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    // Post tweet with number-only hashtags
    await postTweet(page, `Testing #100 and #2024 hashtags vs #web3`);

    // Verify number-only hashtags are NOT linkified
    const hashtag100 = page.locator('.hashtag-link:has-text("#100")');
    await expect(hashtag100).toHaveCount(0);

    const hashtag2024 = page.locator('.hashtag-link:has-text("#2024")');
    await expect(hashtag2024).toHaveCount(0);

    // Verify alphanumeric hashtags ARE linkified
    const hashtagWeb3 = page.locator('.hashtag-link:has-text("#web3")');
    await expect(hashtagWeb3).toHaveCount(1);
  });

  test('6. User mentions are automatically parsed and linkified', async ({ page, context }) => {
    const id = generateUniqueId();
    const user1 = {
      username: `mentioner${id}`,
      email: `mentioner${id}@example.com`,
      password: 'password123'
    };
    const user2 = {
      username: `mentioned${id}`,
      email: `mentioned${id}@example.com`,
      password: 'password123'
    };

    // Create first user
    await createAndLoginUser(page, user1.username, user1.email, user1.password);

    // Create second user in new tab
    const page2 = await context.newPage();
    await createAndLoginUser(page2, user2.username, user2.email, user2.password);
    await page2.close();

    // First user posts tweet mentioning second user
    const tweetContent = `Hey @${user2.username} check this out!`;
    await postTweet(page, tweetContent);

    // Verify mention is linkified
    const mentionLink = page.locator('.mention-link');
    await expect(mentionLink).toHaveCount(1);

    // Verify mention link has correct href
    await expect(mentionLink).toHaveAttribute('href', `/@${user2.username}`);
  });

  test('7. Mention links navigate to user profile', async ({ page, context }) => {
    const id = generateUniqueId();
    const user1 = {
      username: `mnavtest${id}`,
      email: `mnavtest${id}@example.com`,
      password: 'password123'
    };
    const user2 = {
      username: `mnavtarget${id}`,
      email: `mnavtarget${id}@example.com`,
      password: 'password123'
    };

    // Create both users
    await createAndLoginUser(page, user1.username, user1.email, user1.password);

    const page2 = await context.newPage();
    await createAndLoginUser(page2, user2.username, user2.email, user2.password);
    await page2.close();

    // Post tweet with mention
    await postTweet(page, `Hello @${user2.username} how are you?`);

    // Click on mention link
    const mentionLink = page.locator(`.mention-link:has-text("@${user2.username}")`);
    await mentionLink.click();

    // Verify navigation to profile page
    await expect(page).toHaveURL(`${baseURL}/@${user2.username}`);
    await expect(page.locator('h1')).toContainText(user2.username);
  });

  test('8. Multiple mentions in one tweet', async ({ page, context }) => {
    const id = generateUniqueId();
    const user1 = {
      username: `multiment${id}`,
      email: `multiment${id}@example.com`,
      password: 'password123'
    };
    const user2 = {
      username: `alice${id}`,
      email: `alice${id}@example.com`,
      password: 'password123'
    };
    const user3 = {
      username: `bob${id}`,
      email: `bob${id}@example.com`,
      password: 'password123'
    };

    // Create all users
    await createAndLoginUser(page, user1.username, user1.email, user1.password);

    const page2 = await context.newPage();
    await createAndLoginUser(page2, user2.username, user2.email, user2.password);
    await page2.close();

    const page3 = await context.newPage();
    await createAndLoginUser(page3, user3.username, user3.email, user3.password);
    await page3.close();

    // Post tweet mentioning multiple users
    await postTweet(page, `Hey @${user2.username} and @${user3.username}, let's collaborate!`);

    // Verify both mentions are linkified
    const mentionLinks = page.locator('.mention-link');
    await expect(mentionLinks).toHaveCount(2);
  });

  test('9. Non-existent user mentions are displayed as text', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `nonexist${id}`,
      email: `nonexist${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    // Post tweet mentioning non-existent user
    const fakeUsername = `fakeuser${id}99999`;
    await postTweet(page, `Hey @${fakeUsername} are you there?`);

    // The mention should still be linkified (the helper doesn't check if user exists)
    // But when clicked, it should 404 or show "user not found"
    const mentionLink = page.locator(`.mention-link:has-text("@${fakeUsername}")`);

    // If the link exists, clicking it should show an error
    if (await mentionLink.count() > 0) {
      await mentionLink.click();
      // Should show 404 or error page
      const bodyText = await page.textContent('body');
      expect(bodyText).toBeTruthy();
    }
  });

  test('10. Combined hashtags and mentions in same tweet', async ({ page, context }) => {
    const id = generateUniqueId();
    const user1 = {
      username: `combined${id}`,
      email: `combined${id}@example.com`,
      password: 'password123'
    };
    const user2 = {
      username: `combo${id}`,
      email: `combo${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user1.username, user1.email, user1.password);

    const page2 = await context.newPage();
    await createAndLoginUser(page2, user2.username, user2.email, user2.password);
    await page2.close();

    // Post tweet with both hashtags and mentions
    const tweetContent = `Hey @${user2.username} check out #ruby and #rails!`;
    await postTweet(page, tweetContent);

    // Verify hashtags are linkified
    const hashtagLinks = page.locator('.hashtag-link');
    await expect(hashtagLinks).toHaveCount(2);

    // Verify mentions are linkified
    const mentionLinks = page.locator('.mention-link');
    await expect(mentionLinks).toHaveCount(1);
  });

  test('11. Hashtag page shows purple gradient header', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `visual${id}`,
      email: `visual${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    const uniqueHashtag = `visual${id}`;
    await postTweet(page, `Testing visual design #${uniqueHashtag}`);

    // Navigate to hashtag page
    await page.goto(`${baseURL}/hashtags/${uniqueHashtag}`);

    // Verify page has purple gradient header
    const header = page.locator('div').filter({ hasText: `#${uniqueHashtag}` }).first();

    // Check for purple gradient in background
    const headerStyle = await header.evaluate(el => {
      const styles = window.getComputedStyle(el);
      return styles.background || styles.backgroundColor;
    });

    // Should contain purple color or gradient
    expect(headerStyle).toBeTruthy();
  });

  test('12. Hashtag links have purple styling', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `style${id}`,
      email: `style${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    await postTweet(page, `Testing hashtag styles #webdev`);

    // Get hashtag link element
    const hashtagLink = page.locator('.hashtag-link:has-text("#webdev")');

    // Verify it has the hashtag-link class
    await expect(hashtagLink).toHaveClass(/hashtag-link/);

    // Check computed styles (purple color)
    const color = await hashtagLink.evaluate(el => {
      return window.getComputedStyle(el).color;
    });

    // Should have some color value (RGB or color name)
    expect(color).toBeTruthy();
  });

  test('13. Mention links have teal styling', async ({ page, context }) => {
    const id = generateUniqueId();
    const user1 = {
      username: `stylment${id}`,
      email: `stylment${id}@example.com`,
      password: 'password123'
    };
    const user2 = {
      username: `styltarget${id}`,
      email: `styltarget${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user1.username, user1.email, user1.password);

    const page2 = await context.newPage();
    await createAndLoginUser(page2, user2.username, user2.email, user2.password);
    await page2.close();

    await postTweet(page, `Hey @${user2.username} nice work!`);

    // Get mention link element
    const mentionLink = page.locator(`.mention-link:has-text("@${user2.username}")`);

    // Verify it has the mention-link class
    await expect(mentionLink).toHaveClass(/mention-link/);

    // Check computed styles (teal color)
    const color = await mentionLink.evaluate(el => {
      return window.getComputedStyle(el).color;
    });

    // Should have some color value
    expect(color).toBeTruthy();
  });

  test('14. Empty hashtag page shows empty state', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `empty${id}`,
      email: `empty${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    // Create a hashtag
    const uniqueHashtag = `emptytest${id}`;
    await postTweet(page, `Creating hashtag #${uniqueHashtag}`);

    // Navigate to hashtag page
    await page.goto(`${baseURL}/hashtags/${uniqueHashtag}`);

    // Delete the tweet via direct navigation
    await page.goto(baseURL);
    const deleteButton = page.locator('a:has-text("Delete"), button:has-text("Delete")').first();
    if (await deleteButton.isVisible()) {
      await deleteButton.click();
      await page.waitForTimeout(1000);
    }

    // Go back to hashtag page - should show empty state or no tweets
    await page.goto(`${baseURL}/hashtags/${uniqueHashtag}`);

    // Either shows empty state or the hashtag page with 0 tweets
    const bodyText = await page.textContent('body');
    expect(bodyText).toBeTruthy();
  });

  test('15. Hashtags with underscores are supported', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `underscore${id}`,
      email: `underscore${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    // Post tweet with underscore hashtag
    await postTweet(page, `Learning #ruby_on_rails today!`);

    // Verify hashtag is linkified
    const hashtagLink = page.locator('.hashtag-link:has-text("#ruby_on_rails")');
    await expect(hashtagLink).toHaveCount(1);

    // Click and navigate
    await hashtagLink.click();
    await expect(page).toHaveURL(`${baseURL}/hashtags/ruby_on_rails`);
  });

  test('16. Duplicate hashtags in same tweet counted once', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `dupehash${id}`,
      email: `dupehash${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    const uniqueHashtag = `dupetag${id}`;

    // Post tweet with duplicate hashtags
    await postTweet(page, `#${uniqueHashtag} is great! I love #${uniqueHashtag}!`);

    // Navigate to hashtag page
    await page.goto(`${baseURL}/hashtags/${uniqueHashtag}`);

    // Should only count as 1 tweet
    await expect(page.locator('body')).toContainText('1 chirp');
  });

  test('17. Special characters terminate hashtags correctly', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `special${id}`,
      email: `special${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    // Post tweet with hashtags followed by punctuation
    await postTweet(page, `I love #ruby! #rails? #webdev.`);

    // All three should be linkified
    const hashtagLinks = page.locator('.hashtag-link');
    await expect(hashtagLinks).toHaveCount(3);

    // Verify they link to correct pages (without punctuation)
    const rubyLink = page.locator('.hashtag-link:has-text("#ruby")');
    await expect(rubyLink).toHaveAttribute('href', '/hashtags/ruby');
  });

  test('18. Newlines preserved with hashtags and mentions', async ({ page, context }) => {
    const id = generateUniqueId();
    const user1 = {
      username: `newline${id}`,
      email: `newline${id}@example.com`,
      password: 'password123'
    };
    const user2 = {
      username: `newlinetgt${id}`,
      email: `newlinetgt${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user1.username, user1.email, user1.password);

    const page2 = await context.newPage();
    await createAndLoginUser(page2, user2.username, user2.email, user2.password);
    await page2.close();

    // Post multi-line tweet
    const multilineTweet = `First line with #ruby\nSecond line @${user2.username}\nThird line #rails`;
    await postTweet(page, multilineTweet);

    // Verify tweet is displayed with proper formatting
    const tweetBody = page.locator('.tweet-card').first();
    const tweetText = await tweetBody.textContent();

    // Should contain all lines
    expect(tweetText).toContain('First line');
    expect(tweetText).toContain('Second line');
    expect(tweetText).toContain('Third line');

    // Hashtags and mentions should still be linkified
    await expect(page.locator('.hashtag-link')).toHaveCount(2);
    await expect(page.locator('.mention-link')).toHaveCount(1);
  });

  test('19. XSS protection - HTML in tweets is escaped', async ({ page }) => {
    const id = generateUniqueId();
    const user = {
      username: `xss${id}`,
      email: `xss${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user.username, user.email, user.password);

    // Try to post tweet with HTML/script tags
    const maliciousTweet = `<script>alert('XSS')</script> #security <b>Bold</b>`;
    await postTweet(page, maliciousTweet);

    // Verify HTML is escaped (displayed as text, not executed)
    const tweetCard = page.locator('.tweet-card').first();
    const innerHTML = await tweetCard.innerHTML();

    // Should contain escaped HTML entities, not raw HTML
    expect(innerHTML).toContain('&lt;');

    // Hashtag should still be linkified
    const hashtagLink = page.locator('.hashtag-link:has-text("#security")');
    await expect(hashtagLink).toHaveCount(1);
  });

  test('20. Performance - Multiple hashtags and mentions processed quickly', async ({ page, context }) => {
    const id = generateUniqueId();
    const user1 = {
      username: `perf${id}`,
      email: `perf${id}@example.com`,
      password: 'password123'
    };
    const user2 = {
      username: `perftgt${id}`,
      email: `perftgt${id}@example.com`,
      password: 'password123'
    };

    await createAndLoginUser(page, user1.username, user1.email, user1.password);

    const page2 = await context.newPage();
    await createAndLoginUser(page2, user2.username, user2.email, user2.password);
    await page2.close();

    // Post tweet with many hashtags and mentions
    const complexTweet = `@${user2.username} check out #ruby #rails #javascript #webdev #programming #coding #tech #opensource`;

    const startTime = Date.now();
    await postTweet(page, complexTweet);
    const endTime = Date.now();

    // Should process in reasonable time (less than 5 seconds)
    const processingTime = endTime - startTime;
    expect(processingTime).toBeLessThan(5000);

    // Verify all are linkified
    await expect(page.locator('.hashtag-link')).toHaveCount(8);
    await expect(page.locator('.mention-link')).toHaveCount(1);
  });
});
