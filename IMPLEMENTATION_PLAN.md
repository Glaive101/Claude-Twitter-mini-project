# Twitter Clone - Implementation Plan

## Project Overview
A simplified Ruby on Rails Twitter clone designed to run on a single laptop for learning and development purposes.

---

## Implementation Methodology

### UI-First Development Approach

**IMPORTANT**: All UI design follows the **ChirpFlow 2.0** design system documented in [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md). Always reference that document for colors, typography, component styles, layouts, and animations.

### Comprehensive Testing Philosophy

**CRITICAL**: At the end of EACH phase, run the FULL test suite and manually test ALL features implemented so far, not just the current phase's features. This ensures:
- No regressions in previous features
- Integration between phases works correctly
- Cumulative functionality is verified at each milestone
- Issues are caught early before they compound

1. **Design & Build UI First** - Use frontend-design plugin and Playwright to create the interface following ChirpFlow 2.0 specifications
2. **Implement Backend** - Use ruby-rails-developer agent to build Rails backend
3. **Test Continuously** - Perform intermittent testing throughout development
4. **Verify & Refactor** - After each sub-step:
   - Refactor implementation for code quality
   - Write comprehensive tests (model + controller + integration)
   - **Run FULL test suite** (`rails test`) - not just new tests
   - Verify ALL features work (current + all previous phases)
   - Perform end-to-end manual testing of complete workflows
   - Verify satisfactory test coverage achieved (>80% overall)
   - Verify implementation remains in scope
   - **Verify UI matches ChirpFlow 2.0 design system**
   - If not satisfactory, repeat sub-step

### Development Cycle for Each Feature
```
┌─────────────────────────────────────────┐
│ 1. UI Design & Implementation           │
│    - Reference UI_DESIGN_PLAN.md        │
│    - Use frontend-design plugin         │
│    - Build with Playwright              │
│    - Follow ChirpFlow 2.0 specs         │
│    - Iterate until satisfied            │
└──────────────┬──────────────────────────┘
               ↓
┌─────────────────────────────────────────┐
│ 2. Backend Implementation               │
│    - Use ruby-rails-developer agent     │
│    - Implement models, controllers      │
│    - Connect to UI                      │
└──────────────┬──────────────────────────┘
               ↓
┌─────────────────────────────────────────┐
│ 3. Intermittent Testing                 │
│    - Test functionality                 │
│    - Verify connections                 │
└──────────────┬──────────────────────────┘
               ↓
┌─────────────────────────────────────────┐
│ 4. Refactor & Verify                    │
│    - Refactor code                      │
│    - Write tests (model/controller/int) │
│    - RUN FULL TEST SUITE (rails test)   │
│    - Test ALL features (current + prev) │
│    - Check >80% coverage (overall)      │
│    - Verify UI matches design system    │
│    - Verify scope compliance            │
│    - Repeat if needed                   │
└─────────────────────────────────────────┘
             ↓
    ✅ Ready for Next Phase
```

**Key Testing Principle**: Every phase builds on previous phases. Testing must verify the entire application works, not just new features.

---

## Design Direction

**All user interface design for this project follows the unified design system documented in [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md).**

### ChirpFlow 2.0 Design System

This project uses the **ChirpFlow 2.0** design system - a distinctive, modern-but-not-minimalistic aesthetic featuring:

- **Brutalist foundation** with bold borders (3-4px), offset shadows, and vibrant personality
- **Unified color palette**: Coral, purple, green, yellow, teal, and sage
- **Rich interactions**: Bounce animations, lift effects, and visual feedback
- **Distinctive components**: Custom buttons, cards, and navigation elements
- **Texture and depth**: Noise overlays, brutal shadows, and gradient accents

### Design Quick Reference

**For ALL UI design decisions**, developers must consult [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md), which provides:

- Complete color palette and CSS variables
- Typography specifications
- Component designs (buttons, cards, forms, navigation)
- Layout structure (desktop and mobile)
- Animation and interaction patterns
- Implementation guidelines
- Verification and testing criteria

**Key Principle**: Every UI element should have personality, depth, and visual interest - avoiding both minimalism and generic clone aesthetics.

---

## Core Features
1. User registration and authentication
2. User profiles with settings
3. Tweet composition (280 character limit)
4. Tweet display and deletion
5. **Follow/follower system**
6. Timeline showing tweets from followed users
7. Like system
8. Hashtag parsing and linking
9. Mention parsing and linking
10. Responsive UI with distinctive design

---

## Technology Stack (Optimized for Single Laptop)

### Backend
- **Ruby**: 3.3+ (already configured)
- **Rails**: 8.1.2 (already installed)
- **Database**: SQLite3 for development (lightweight, no separate server needed)
- **Authentication**: Devise (Ruby gem)

### Frontend
- **Hotwire** (Turbo + Stimulus) - Built into Rails 8, no Node.js required
- **Tailwind CSS** - Standalone CLI version (no Node.js build step)
- **Importmap** - JavaScript without bundler

### Development Tools
- **UI_DESIGN_PLAN.md** - ChirpFlow 2.0 design system specification (reference for ALL UI work)
- **frontend-design plugin** - For creating UI following the design system
- **Playwright** - For building and testing UI components
- **ruby-rails-developer agent** - For backend implementation following SOLID/DRY principles

### Storage & Caching
- **File Storage**: Active Storage with local disk
- **Caching**: Rails.cache with file-based store
- **Sessions**: Cookie-based

### Background Jobs
- **Solid Queue** - Already included in Rails 8, uses SQLite

### Why This Stack Works on a Single Laptop
- ✅ No external services required (Redis, PostgreSQL, etc.)
- ✅ Everything runs in a single Rails process
- ✅ Minimal memory footprint
- ✅ No Docker or complex setup needed
- ✅ Can run on any laptop with Ruby installed

---

## PHASE 0: PROJECT INITIALIZATION

### Step 0.1: Initial Rails Setup
**Goal**: Configure essential gems and baseline project structure

**Tasks**:
1. Add required gems to Gemfile
   ```bash
   # Uncomment bcrypt (should already be in Gemfile)
   bundle add devise
   bundle add kaminari
   bundle add tailwindcss-rails
   bundle install
   ```

2. Install Tailwind CSS
   ```bash
   rails tailwindcss:install
   ```

3. Verify setup
   ```bash
   rails s
   # Visit http://localhost:3000 - should see Rails welcome page
   ```

**Files Modified**:
- `Gemfile`
- Tailwind configuration files created

**Verification**:
- ✅ `bundle install` completes successfully
- ✅ Server starts without errors
- ✅ Tailwind CSS loading properly

---

## PHASE 1: USER AUTHENTICATION & PROFILES

### Sub-Step 1.1: UI Design & Build (Authentication Pages)

**Goal**: Design and build authentication UI (registration, login, profile pages)

**Design Reference**: Follow **ChirpFlow 2.0** design system from [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md)
- See "Auth Pages (Login/Signup) Updates" section for specifications
- Use color palette, typography, and component styles as defined
- Apply brutal shadows, bold borders, and bounce animations

**Process**:
1. **Use frontend-design plugin** to create:
   - Registration page with ChirpFlow 2.0 styling
   - Login page with brutalist card design
   - User profile page (will be updated in Phase 2 of UI plan)
   - Settings page with consistent form styling

2. **Build with Playwright**:
   - Implement forms using ChirpFlow component patterns
   - Add brutal shadows (8px 8px) and 4px borders
   - Style inputs with cream backgrounds and coral focus states
   - Implement bounce animations and lift hover effects
   - Iterate until satisfied with design and UX

**Deliverables**:
- HTML/ERB templates following UI_DESIGN_PLAN.md
- ChirpFlow 2.0 styling applied
- Responsive design (mobile/desktop breakpoints)
- Animated interactions per design system

**Verification Questions**:
- ✅ Does the design match ChirpFlow 2.0 specifications?
- ✅ Are colors from the unified palette (coral/purple/teal)?
- ✅ Do borders and shadows follow brutal style guidelines?
- ✅ Are forms responsive on mobile?
- ✅ **Am I satisfied with the UI?** (If no, iterate)

---

### Sub-Step 1.2: Backend Implementation (Authentication System)

**Goal**: Use ruby-rails-developer agent to implement authentication backend

**Process**:
1. **Request ruby-rails-developer agent** to:
   - Install and configure Devise
   - Generate User model with username field
   - Add validations (username: unique, 3-15 chars, alphanumeric)
   - Set up authentication routes
   - Configure Devise controllers
   - Connect to UI templates from Step 1.1

2. **Intermittent Testing**:
   - Test user registration flow
   - Test login/logout functionality
   - Test username validation
   - Verify data persists in database

**Deliverables**:
- User model with Devise
- Authentication controllers
- Database migrations
- Model validations
- Integration with UI

**Testing Checkpoints**:
- ✅ Can register new user with username
- ✅ Registration fails with invalid username
- ✅ Can login with credentials
- ✅ Can logout
- ✅ Session persists across requests
- ✅ Unauthenticated users redirected to login

---

### Sub-Step 1.3: Refactor & Verify (Authentication)

**Goal**: Ensure code quality and test coverage

**Process**:
1. **Refactor Implementation**:
   - Review code for SOLID principles
   - Extract common logic into helpers
   - Ensure DRY principles followed
   - Clean up any redundant code

2. **Verify Test Coverage**:
   - Check model tests exist (User validations)
   - Check controller tests exist (auth flows)
   - Add missing tests
   - Aim for >80% coverage on auth code

3. **Run Full Test Suite**:
   - Run `rails test` to verify ALL existing functionality
   - Ensure all tests pass (not just new tests)
   - Fix any regressions or broken tests
   - Verify test coverage remains >80% overall

4. **End-to-End Testing**:
   - Manually test complete user registration flow
   - Manually test login/logout functionality
   - Verify all authentication features work as expected
   - Document any issues found

5. **Verify Scope Compliance**:
   - Feature matches planned scope? ✅
   - No feature creep occurred? ✅
   - Performance acceptable on single laptop? ✅

**If verification fails**: Return to Sub-Step 1.2 and repeat

**Deliverables**:
- Refactored code
- Comprehensive test suite (model + controller + integration)
- Test coverage report showing >80% coverage
- Passing test suite for ALL features implemented so far
- Scope verification checklist

---

### Sub-Step 1.4: UI Design & Build (Profile Pages)

**Goal**: Design user profile display and editing

**Design Reference**: Follow **ChirpFlow 2.0** design system from [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md)
- See "Profile Page Updates" section for specifications
- Use coral/purple gradient header with 4px border
- Apply brutalist card styling with offset shadows
- Include emoji icons for profile information

**Process**:
1. **Use frontend-design plugin** for:
   - Profile header with coral/purple gradient background
   - Stat boxes with 3px borders and hover lift effects
   - Bio section with Georgia serif typography
   - Edit profile form matching ChirpFlow input styles

2. **Build with Playwright**:
   - Implement gradient avatar with slight rotation (-3deg)
   - Build stat boxes (cream bg, 3px border, 4px shadow)
   - Add emoji icons for location/website/bio
   - Apply lift transforms on hover
   - Iterate until satisfied

**Deliverables**:
- Profile templates following UI_DESIGN_PLAN.md specifications
- Responsive layouts (desktop sidebar, mobile full-width)
- ChirpFlow 2.0 consistent styling

---

### Sub-Step 1.5: Backend Implementation (User Profiles)

**Goal**: Use ruby-rails-developer agent for profile functionality

**Process**:
1. **Request ruby-rails-developer agent** to:
   - Add profile fields to User model (bio, location, website)
   - Create UsersController (show action)
   - Create SettingsController (edit, update actions)
   - Add routes for profile pages
   - Add validations (bio max 160 chars, website format)

2. **Intermittent Testing**:
   - View user profile
   - Edit profile information
   - Update settings
   - Validate field constraints

**Testing Checkpoints**:
- ✅ Profile page displays at /:username
- ✅ Can update bio, location, website
- ✅ Validation works (bio length, website format)
- ✅ Changes persist

---

### Sub-Step 1.6: Refactor & Verify (User Profiles)

**Goal**: Code quality and test coverage for profiles

**Process**:
1. **Refactor Implementation**:
   - Review code for SOLID principles
   - Extract common logic into helpers
   - Ensure DRY principles followed

2. **Verify Test Coverage**:
   - Check model tests (User profile validations)
   - Check controller tests (UsersController, SettingsController)
   - Add missing tests for profile functionality

3. **Run Full Test Suite**:
   - Run `rails test` to verify ALL existing functionality
   - Ensure authentication + profile features all pass
   - Fix any regressions
   - Verify >80% overall coverage

4. **End-to-End Testing**:
   - Register new user → view profile → edit profile → save
   - Verify all profile fields display and save correctly
   - Test validation errors
   - Test all authentication features still work

5. **Verify Scope Compliance**:
   - Feature matches planned scope? ✅
   - No feature creep occurred? ✅

**If verification fails**: Return to Sub-Step 1.5

---

## PHASE 2: TWEET COMPOSITION & DISPLAY

### Sub-Step 2.1: UI Design & Build (Tweet Interface)

**Goal**: Design tweet composition and display UI

**Design Reference**: Tweet cards already use **ChirpFlow** brutalist style (existing implementation)
- Verify consistency with [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md) color palette
- Ensure 4px borders, brutal shadows (8px 8px), and bounce animations
- Character counter should use Georgia serif font

**Process**:
1. **Review existing tweet UI** to ensure alignment with ChirpFlow 2.0:
   - Tweet cards should have 4px borders and brutal shadows
   - Composer uses cream background with 3px border
   - Character counter matches design system
   - Action buttons prepared for like button integration (Phase 5)

2. **Build/Update with Playwright**:
   - Verify tweet cards use unified color palette
   - Ensure composer has coral/yellow gradient accents
   - Confirm character counter animations (color change at limits)
   - Prepare slots for like button (to be added in Phase 5)
   - Iterate until satisfied

**Deliverables**:
- Tweet composer following ChirpFlow 2.0 specifications
- Tweet card component with consistent styling
- Character counter Stimulus controller
- Timeline layout ready for navigation integration

**Verification Questions**:
- ✅ Do tweet cards match ChirpFlow brutalist style?
- ✅ Are colors from the unified palette?
- ✅ Do borders and shadows follow design system?
- ✅ Is character counter styled per specifications?
- ✅ **Am I satisfied with the UI?** (If no, iterate)

---

### Sub-Step 2.2: Backend Implementation (Tweet System)

**Goal**: Use ruby-rails-developer agent for tweet backend

**Process**:
1. **Request ruby-rails-developer agent** to:
   - Create Tweet model (user_id, content)
   - Add validations (content: present, max 280 chars)
   - Create TweetsController (index, create, show, destroy)
   - Add Kaminari pagination (25 per page)
   - Set root route to tweets#index
   - Add authorization (only delete own tweets)
   - Connect to UI from Step 2.1

2. **Intermittent Testing**:
   - Post a tweet
   - View tweet in timeline
   - Delete own tweet
   - Cannot delete other's tweets
   - Pagination works
   - Character limit enforced

**Testing Checkpoints**:
- ✅ Can post tweet with <= 280 chars
- ✅ Cannot post tweet > 280 chars
- ✅ Tweet appears in timeline immediately
- ✅ Can delete own tweets
- ✅ Cannot delete others' tweets
- ✅ Pagination shows 25 tweets per page
- ✅ Tweet persists in database

---

### Sub-Step 2.3: Refactor & Verify (Tweet System)

**Goal**: Ensure quality and coverage

**Process**:
1. **Refactor Implementation**:
   - Extract tweet-related helpers
   - Clean up TweetsController
   - Review SOLID/DRY principles

2. **Verify Test Coverage**:
   - Check Tweet model tests (validations, associations)
   - Check TweetsController tests (create, show, destroy)
   - Add integration tests for tweet workflows

3. **Run Full Test Suite**:
   - Run `rails test` to verify ALL existing functionality
   - Ensure Phase 1 (auth + profiles) + Phase 2 (tweets) all pass
   - Fix any regressions in previous features
   - Verify >80% overall coverage

4. **End-to-End Testing**:
   - Register → login → post tweet → view timeline → delete tweet
   - Verify character counter works
   - Test pagination
   - Verify all Phase 1 features still work (auth, profiles)
   - Test authorization (cannot delete others' tweets)

5. **Verify Scope Compliance**:
   - Feature matches planned scope? ✅
   - No feature creep occurred? ✅

**If verification fails**: Return to Sub-Step 2.2

---

## PHASE 3: FOLLOW/FOLLOWER SYSTEM

### Sub-Step 3.1: UI Design & Build (Follow UI)

**Goal**: Design follow button and follower/following pages

**Design Reference**: Follow **ChirpFlow 2.0** design system from [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md)
- See "Follow Button (Phase 3)" section for exact specifications
- Not Following: Teal background, white text, "FOLLOW" (uppercase)
- Following: Transparent bg, teal border/text
- Hover on Following: Purple background, white text, "UNFOLLOW"

**Process**:
1. **Use frontend-design plugin** to create:
   - Follow button with 3px border, 6px shadow, teal/purple states
   - Bounce animation on click using `cubic-bezier(0.34, 1.56, 0.64, 1)`
   - Follower/following count badges in stat boxes (cream bg, borders)
   - User list pages with ChirpFlow card styling

2. **Build with Playwright**:
   - Implement follow button state machine per design specs
   - Add lift transform on hover (`translate(-2px, -2px)`)
   - Build stat boxes with 3px borders and 4px shadows
   - Create user list cards matching profile card style
   - Iterate until satisfied

**Deliverables**:
- Follow button partial following UI_DESIGN_PLAN.md
- Turbo Frame integration for seamless updates
- User list pages with ChirpFlow 2.0 styling

---

### Sub-Step 3.2: Backend Implementation (Follow System)

**Goal**: Use ruby-rails-developer agent for follow functionality

**Process**:
1. **Request ruby-rails-developer agent** to:
   - Create Relationship model (follower_id, followed_id)
   - Add unique index on [follower_id, followed_id]
   - Add User associations (following, followers)
   - Create RelationshipsController (create, destroy)
   - Add counter caches (followers_count, following_count)
   - Add UsersController methods (followers, following)
   - Implement Turbo Stream responses
   - Connect to UI from Step 3.1

2. **Intermittent Testing**:
   - Follow a user
   - Unfollow a user
   - View followers list
   - View following list
   - Counts update correctly
   - Cannot follow self

**Testing Checkpoints**:
- ✅ Can follow another user
- ✅ Follow button updates without page reload
- ✅ Can unfollow user
- ✅ Follower count increments/decrements
- ✅ Following count increments/decrements
- ✅ Followers page shows list
- ✅ Following page shows list
- ✅ Cannot follow yourself

---

### Sub-Step 3.3: Backend Enhancement (Timeline with Followed Users)

**Goal**: Update timeline to show followed users' tweets

**Process**:
1. **Request ruby-rails-developer agent** to:
   - Modify TweetsController#index
   - Show tweets from current_user + followed users
   - Maintain performance with includes/joins
   - Keep pagination working

2. **Intermittent Testing**:
   - Follow user → their tweets appear
   - Unfollow user → their tweets disappear
   - Timeline performance acceptable

**Testing Checkpoints**:
- ✅ Timeline shows own tweets
- ✅ Timeline shows followed users' tweets
- ✅ Timeline excludes unfollowed users
- ✅ No N+1 queries
- ✅ Pagination still works

---

### Sub-Step 3.3.1: UI Enhancement (Sidebar Followers Tab)

**Goal**: Add quick access to followers from sidebar navigation

**Process**:
1. **Update Sidebar Navigation**:
   - Add Followers tab with 👥 emoji icon
   - Link to current user's followers page
   - Position between Profile and Settings tabs
   - Follow ChirpFlow 2.0 navigation styling

**Deliverables**:
- Updated sidebar partial with Followers link
- Consistent navigation experience

**Testing Checkpoints**:
- ✅ Followers tab visible in sidebar when logged in
- ✅ Clicking tab navigates to user's followers page
- ✅ Active state highlights correctly on followers page
- ✅ Navigation follows ChirpFlow 2.0 design

**Files Modified**:
- `app/views/layouts/_sidebar.html.erb`

---

### Sub-Step 3.4: Refactor & Verify (Follow System)

**Goal**: Ensure quality and coverage

**Process**:
1. **Refactor Implementation**:
   - Review relationship logic
   - Optimize follow/unfollow queries
   - Extract helper methods

2. **Verify Test Coverage**:
   - Check Relationship model tests
   - Check RelationshipsController tests
   - Check User association tests (following/followers)
   - Add integration tests for follow workflows

3. **Run Full Test Suite**:
   - Run `rails test` to verify ALL existing functionality
   - Ensure Phases 1-3 all pass (auth + profiles + tweets + follows)
   - Fix any regressions in previous features
   - Verify >80% overall coverage

4. **End-to-End Testing**:
   - Register → login → post tweet → follow user → view timeline
   - Verify followed users' tweets appear in timeline
   - Test follow/unfollow button states
   - Test follower/following counts update correctly
   - Verify all Phase 1-2 features still work
   - Test authorization (cannot follow yourself)

5. **Performance Check**:
   - Check timeline query performance with following users
   - Verify no N+1 queries
   - Ensure acceptable performance on laptop

6. **Verify Scope Compliance**:
   - Feature matches planned scope? ✅
   - No feature creep occurred? ✅

**If verification fails**: Return to Sub-Step 3.2 or 3.3

**Bug Fixes During Phase 3**:
- Fixed `NoMethodError` in settings by correcting route helper name from `user_profile_path` to `user_path`
- Updated all references to use correct Rails route helper convention

**Files Fixed**:
- `app/views/settings/edit.html.erb` (line 77)
- `app/controllers/settings_controller.rb` (line 12)
- `app/views/home/index.html.erb` (line 506)

---

## PHASE 4: HASHTAG & MENTION PARSING

### Sub-Step 4.1: UI Design & Build (Hashtag/Mention Links)

**Goal**: Design how hashtags and mentions appear in tweets

**Design Reference**: Follow **ChirpFlow 2.0** design system from [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md)
- See "Hashtag & Mention Links (Phase 4)" section for specifications
- Hashtags: Purple (#6A4C93) with light purple background, 3px bottom border
- Mentions: Teal (#0d7377) with light teal background, 3px bottom border
- Hover: Full background color, white text, lift transform

**Process**:
1. **Use frontend-design plugin** to create:
   - Hashtag inline styling (purple, light bg, 3px border, bold)
   - Mention inline styling (teal, light bg, 3px border)
   - Hashtag page header with purple gradient banner and 4px border
   - Hover states with lift effect and full background fill

2. **Build with Playwright**:
   - Implement hashtag link helper with purple styling
   - Implement mention link helper with teal styling
   - Create hashtag page template (purple header, count badge, timeline)
   - Add smooth hover transitions
   - Iterate until satisfied

**Deliverables**:
- Tweet parser helper for linkification
- Hashtag/mention styles following UI_DESIGN_PLAN.md
- Hashtag page template with ChirpFlow 2.0 design

---

### Sub-Step 4.2: Backend Implementation (Hashtag System)

**Goal**: Use ruby-rails-developer agent for hashtag parsing

**Process**:
1. **Request ruby-rails-developer agent** to:
   - Create Hashtag model (name)
   - Create TweetHashtag join model
   - Create TweetParserService (extract hashtags with regex)
   - Add Tweet after_create callback to parse
   - Create HashtagsController (show action)
   - Create linkify helper (convert #text to links)
   - Connect to UI from Step 4.1

2. **Intermittent Testing**:
   - Post tweet with #hashtag
   - Hashtag becomes clickable link
   - Click hashtag shows all tweets with tag
   - Multiple hashtags work

**Testing Checkpoints**:
- ✅ Tweet "#hello #world" creates 2 hashtag records
- ✅ Hashtags are clickable in UI
- ✅ Hashtag page shows correct tweets
- ✅ Case-insensitive (#Hello = #hello)
- ✅ Duplicate hashtags handled

---

### Sub-Step 4.3: Backend Implementation (Mention System)

**Goal**: Use ruby-rails-developer agent for mention parsing

**Process**:
1. **Request ruby-rails-developer agent** to:
   - Create Mention model (tweet_id, user_id)
   - Update TweetParserService to extract mentions
   - Find users by username for mentions
   - Update linkify helper for @mentions
   - Connect to UI

2. **Intermittent Testing**:
   - Post tweet with @username
   - Mention becomes clickable link
   - Click mention goes to user profile
   - Invalid usernames not linked

**Testing Checkpoints**:
- ✅ Tweet "@user hello" creates mention
- ✅ Mention is clickable
- ✅ Click goes to user profile
- ✅ Invalid username not clickable
- ✅ Multiple mentions work

---

### Sub-Step 4.4: Refactor & Verify (Hashtags & Mentions)

**Goal**: Ensure quality and coverage

**Process**:
1. **Refactor Implementation**:
   - Review TweetParserService logic
   - Clean up linkify helpers
   - Optimize hashtag/mention queries

2. **Verify Test Coverage**:
   - Check Hashtag model tests
   - Check Mention model tests
   - Check TweetParserService tests
   - Check HashtagsController tests
   - Add integration tests for hashtag/mention workflows

3. **Run Full Test Suite**:
   - Run `rails test` to verify ALL existing functionality
   - Ensure Phases 1-4 all pass (auth + profiles + tweets + follows + hashtags/mentions)
   - Fix any regressions in previous features
   - Verify >80% overall coverage

4. **End-to-End Testing**:
   - Post tweet with #hashtags and @mentions
   - Verify hashtags are clickable and styled correctly
   - Verify mentions are clickable and link to profiles
   - Test hashtag page shows all tweets with that tag
   - Verify all Phase 1-3 features still work
   - Test parsing edge cases (multiple hashtags, invalid mentions)

5. **Verify Scope Compliance**:
   - Feature matches planned scope? ✅
   - No feature creep occurred? ✅

**If verification fails**: Return to Sub-Step 4.2 or 4.3

---

## PHASE 5: LIKE SYSTEM

### Sub-Step 5.1: UI Design & Build (Like Button)

**Goal**: Design like button and interaction

**Design Reference**: Follow **ChirpFlow 2.0** design system from [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md)
- See "Like Button (Phase 5)" section for exact specifications
- Unliked: Transparent background, 3px border, 🤍 white heart emoji
- Liked: Coral background (#FF6B6B), white text, ❤️ red heart emoji
- Animation: Heart burst (scale 1 → 1.4 → 1) on click

**Process**:
1. **Use frontend-design plugin** to create:
   - Like button with 3px border and coral fill on liked state
   - Heart burst animation using scale keyframes
   - Lift transform on hover
   - Count badge in Georgia serif font

2. **Build with Playwright**:
   - Implement heart burst animation on toggle
   - Add lift effect hover state
   - Style count display with serif typography
   - Integrate with Turbo Frames for seamless updates
   - Iterate until satisfied

**Deliverables**:
- Like button partial following UI_DESIGN_PLAN.md
- Stimulus controller for heart burst animation
- Turbo Stream responses for state updates

---

### Sub-Step 5.2: Backend Implementation (Like Functionality)

**Goal**: Use ruby-rails-developer agent for like system

**Process**:
1. **Request ruby-rails-developer agent** to:
   - Create Like model (user_id, tweet_id)
   - Add unique index on [user_id, tweet_id]
   - Add counter cache (likes_count on tweets)
   - Create LikesController (create, destroy)
   - Add User helper method (liked?(tweet))
   - Implement Turbo Stream responses
   - Connect to UI from Step 5.1

2. **Intermittent Testing**:
   - Like a tweet
   - Unlike a tweet
   - Like count updates
   - Heart icon toggles
   - No page reload needed

**Testing Checkpoints**:
- ✅ Can like a tweet
- ✅ Heart icon fills without reload
- ✅ Like count increments
- ✅ Can unlike tweet
- ✅ Like count decrements
- ✅ Cannot like same tweet twice
- ✅ Likes persist across sessions

---

### Sub-Step 5.3: Refactor & Verify (Like System)

**Goal**: Ensure quality and coverage

**Process**:
1. **Refactor Implementation**:
   - Review like/unlike logic
   - Optimize like queries and counter caches
   - Clean up LikesController

2. **Verify Test Coverage**:
   - Check Like model tests (validations, uniqueness)
   - Check LikesController tests (create, destroy)
   - Check User#liked? helper tests
   - Add integration tests for like workflows

3. **Run Full Test Suite**:
   - Run `rails test` to verify ALL existing functionality
   - Ensure Phases 1-5 all pass (auth + profiles + tweets + follows + hashtags/mentions + likes)
   - Fix any regressions in previous features
   - Verify >80% overall coverage

4. **End-to-End Testing**:
   - Post tweet → like tweet → unlike tweet
   - Verify heart icon toggles correctly
   - Verify like count increments/decrements
   - Test Turbo Stream updates (no page reload)
   - Verify cannot like same tweet twice
   - Verify all Phase 1-4 features still work

5. **Verify Scope Compliance**:
   - Feature matches planned scope? ✅
   - No feature creep occurred? ✅

**If verification fails**: Return to Sub-Step 5.2

---

## PHASE 6: SETTINGS & PREFERENCES

### Sub-Step 6.1: UI Design & Build (Settings Page)

**Goal**: Design settings/preferences interface

**Design Reference**: Follow **ChirpFlow 2.0** design system from [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md)
- See "Settings Page Updates" section for specifications
- Match profile page card style (4px border, brutal shadow)
- Form inputs consistent with auth pages (cream bg, coral focus)
- Character counter for bio field (160 char limit)

**Process**:
1. **Use frontend-design plugin** to create:
   - Settings card with 4px border and brutal shadow
   - Form inputs with cream background (#FFF8F0) and 3px borders
   - Coral (#FF6B6B) focus states with animated transitions
   - Save button with coral background, uppercase text, brutal shadow
   - Character counter in Georgia serif

2. **Build with Playwright**:
   - Implement form matching ChirpFlow input styles
   - Add bio character counter (160 max) with color feedback
   - Build save button with bounce animation on click
   - Include cancel option with secondary button style
   - Iterate until satisfied

**Deliverables**:
- Settings template following UI_DESIGN_PLAN.md
- Form validation with ChirpFlow visual feedback
- Consistent styling with rest of application

---

### Sub-Step 6.2: Backend Implementation (Settings)

**Goal**: Use ruby-rails-developer agent for settings

**Process**:
1. **Request ruby-rails-developer agent** to:
   - Add profile fields to User (bio, location, website)
   - Add validations (bio max 160, website format)
   - Create SettingsController (edit, update)
   - Add routes
   - Connect to UI from Step 6.1

2. **Intermittent Testing**:
   - Update bio, location, website
   - Validation works
   - Changes persist

**Testing Checkpoints**:
- ✅ Can access settings page
- ✅ Can update profile fields
- ✅ Bio limited to 160 chars
- ✅ Website format validated
- ✅ Changes save to database
- ✅ Empty fields allowed

---

### Sub-Step 6.3: Refactor & Verify (Settings)

**Goal**: Ensure quality and coverage

**Process**:
1. **Refactor Implementation**:
   - Review SettingsController logic
   - Clean up form validations
   - Ensure consistent error handling

2. **Verify Test Coverage**:
   - Check SettingsController tests (edit, update)
   - Check User profile field validations
   - Add integration tests for settings workflows

3. **Run Full Test Suite**:
   - Run `rails test` to verify ALL existing functionality
   - Ensure Phases 1-6 all pass (all features)
   - Fix any regressions in previous features
   - Verify >80% overall coverage

4. **End-to-End Testing**:
   - Navigate to settings → update bio/location/website → save
   - Verify changes appear on profile
   - Test validation errors (bio too long, invalid URL)
   - Verify all Phase 1-5 features still work
   - Test complete user journey from registration to settings

5. **Verify Scope Compliance**:
   - Feature matches planned scope? ✅
   - No feature creep occurred? ✅

**If verification fails**: Return to Sub-Step 6.2

---

## PHASE 7: UI POLISH & FINAL TESTING

### Sub-Step 7.1: Layout & Navigation Design

**Goal**: Create cohesive application layout

**Design Reference**: Follow **ChirpFlow 2.0** design system from [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md)
- See "Navigation Sidebar" and "Layout Structure" sections for specifications
- Desktop: Fixed left sidebar (280px), 4px right border
- Mobile: Hidden sidebar with slide-in drawer, fixed top header with hamburger
- Logo: Tilted gradient square (80x80px) with bird emoji 🐦

**Process**:
1. **Use frontend-design plugin** to create:
   - Sidebar navigation with emoji icons (🏠 Home, 👤 Profile, ⚙️ Settings, 🚪 Logout)
   - Logo design (tilted gradient square with bird emoji)
   - Active state: coral/yellow gradient background
   - Hamburger menu button (3px border, brutal shadow)
   - Background: warm cream (#FFF8F0) with noise texture overlay

2. **Build with Playwright**:
   - Implement sidebar with 280px width, 4px right border
   - Add nav items with hover lift animation
   - Build mobile hamburger menu with slide-in animation
   - Add noise texture overlay (3-5% opacity) to background
   - Create navigation Stimulus controller for mobile toggle
   - Iterate until satisfied

**Deliverables**:
- Application layout following UI_DESIGN_PLAN.md structure
- Sidebar partial with ChirpFlow 2.0 styling
- Navigation controller for mobile interactions
- Responsive layout (desktop sidebar, mobile drawer)

---

### Sub-Step 7.2: Final Polish & Styling

**Goal**: Ensure consistent styling across app with distinctive personality

**Design Reference**: Verify all pages follow **ChirpFlow 2.0** design system from [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md)

**Process**:
1. **Verification Checklist** (from UI_DESIGN_PLAN.md):
   - ✅ Color Consistency: All pages use coral/purple/green/yellow/teal palette
   - ✅ Border Consistency: All cards/buttons have 3-4px solid borders
   - ✅ Shadow Consistency: All shadows are brutal offset style (8px 8px, no blurs)
   - ✅ Animation Consistency: All hover states use lift transform
   - ✅ Typography: Display text uses Georgia serif, body uses DM Sans
   - ✅ Background: Warm cream (#FFF8F0) with noise texture overlay

2. **Polish Tasks**:
   - Fix any UI bugs or inconsistencies
   - Verify responsive behavior on all screen sizes
   - Add loading states (with personality, not generic spinners)
   - Create empty states with helpful messages
   - Ensure all animations use bounce easing
   - Check color contrast for WCAG AA compliance
   - Test with `prefers-reduced-motion` support

**Deliverables**:
- Unified ChirpFlow 2.0 styling across all pages
- Consistent brutal shadows, borders, and animations
- Accessible color contrast and motion preferences
- Smooth animations throughout (60fps)

---

### Sub-Step 7.3: Comprehensive Testing

**Goal**: Verify entire application works end-to-end across ALL phases

**CRITICAL**: This is the final comprehensive test of ALL features implemented in Phases 1-6. Every feature must be tested, not just Phase 7 additions.

**Process**:
1. **Complete Test Suite Development**:
   - **Request ruby-rails-developer agent** to:
     - Review ALL existing tests (Phases 1-6)
     - Fill any gaps in test coverage
     - Write model tests for ALL models (User, Tweet, Relationship, Like, Hashtag, Mention)
     - Write controller tests for ALL controllers
     - Write integration tests for complete user workflows
     - Ensure >80% overall code coverage

2. **Automated Testing - Full Suite**:
   - Run `rails test` to execute ALL tests
   - Verify 100% of tests pass (0 failures, 0 errors)
   - Generate and review coverage report
   - Fix any failing or flaky tests
   - Verify performance of test suite

3. **Complete End-to-End Manual Testing**:

   **Phase 1 Features (Authentication & Profiles)**:
   - [ ] Register new user with valid username
   - [ ] Registration fails with invalid username (validation)
   - [ ] Login with correct credentials
   - [ ] Login fails with incorrect credentials
   - [ ] Logout functionality
   - [ ] View user profile at /:username
   - [ ] Update profile (bio, location, website)
   - [ ] Profile validation works (bio max 160 chars, valid URL)

   **Phase 2 Features (Tweets)**:
   - [ ] Post tweet with <= 280 characters
   - [ ] Post fails with > 280 characters
   - [ ] Character counter updates in real-time
   - [ ] Tweet appears in timeline immediately
   - [ ] Delete own tweet
   - [ ] Cannot delete other users' tweets
   - [ ] Pagination works (25 tweets per page)

   **Phase 3 Features (Follow System)**:
   - [ ] Follow another user
   - [ ] Follow button updates without page reload (Turbo)
   - [ ] Follower count increments
   - [ ] Unfollow user
   - [ ] Following count decrements
   - [ ] View followers list at /:username/followers
   - [ ] View following list at /:username/following
   - [ ] Timeline shows tweets from followed users
   - [ ] Timeline excludes tweets from unfollowed users
   - [ ] Cannot follow yourself
   - [ ] Followers tab accessible from sidebar

   **Phase 4 Features (Hashtags & Mentions)**:
   - [ ] Post tweet with #hashtag - hashtag becomes clickable
   - [ ] Click hashtag shows all tweets with that tag
   - [ ] Case-insensitive hashtag matching (#Hello = #hello)
   - [ ] Post tweet with @mention - mention becomes clickable
   - [ ] Click mention navigates to user profile
   - [ ] Invalid @username not clickable
   - [ ] Multiple hashtags and mentions in single tweet

   **Phase 5 Features (Likes)**:
   - [ ] Like a tweet - heart icon fills
   - [ ] Like count increments without reload
   - [ ] Unlike tweet - heart icon empties
   - [ ] Like count decrements
   - [ ] Cannot like same tweet twice
   - [ ] Likes persist across sessions

   **Phase 6 Features (Settings)**:
   - [ ] Navigate to settings page
   - [ ] Update bio, location, website
   - [ ] Changes save and appear on profile
   - [ ] Bio validation (max 160 chars)
   - [ ] Website validation (valid URL format)
   - [ ] Settings accessible from sidebar

   **Phase 7 Features (UI & Navigation)**:
   - [ ] Sidebar navigation works on all pages
   - [ ] Active state highlights correctly
   - [ ] Mobile hamburger menu functions
   - [ ] Responsive design on mobile devices
   - [ ] ChirpFlow 2.0 styling consistent across all pages
   - [ ] No console errors in browser
   - [ ] All animations smooth (60fps)

4. **Cross-Feature Integration Testing**:
   - [ ] Complete user journey: Register → Post tweet with #hashtag → Follow user → Like tweet → Update profile → Logout → Login
   - [ ] Verify data persistence across sessions
   - [ ] Test authorization (cannot access other users' settings, cannot delete other users' tweets)
   - [ ] Verify all counters update correctly (tweet count, follower count, like count)
   - [ ] Test edge cases (empty states, maximum lengths, special characters)

5. **Performance Testing**:
   - [ ] Timeline loads quickly with many tweets
   - [ ] No N+1 database queries
   - [ ] Page load times acceptable (<2 seconds)
   - [ ] Memory usage reasonable (<500MB)
   - [ ] Application runs smoothly on single laptop

6. **Browser Compatibility**:
   - [ ] Test in Chrome
   - [ ] Test in Firefox
   - [ ] Test in Safari (if available)
   - [ ] Mobile browser testing

**Testing Checkpoints**:
- ✅ ALL automated tests pass (100% pass rate)
- ✅ ALL manual test checkpoints completed
- ✅ >80% test coverage across entire codebase
- ✅ No console errors or warnings
- ✅ No broken links or 404 errors
- ✅ All features from Phases 1-6 working correctly
- ✅ Performance acceptable on target hardware
- ✅ UI matches ChirpFlow 2.0 design system
- ✅ Responsive design works on mobile

**Deliverables**:
- Complete passing test suite for ALL features
- Test coverage report showing >80% coverage
- Manual testing checklist with all items checked
- Performance metrics and benchmarks
- List of any known issues or limitations
- Browser compatibility matrix

**If ANY tests fail or features don't work**: Debug and fix before proceeding to Phase 7.4

---

### Sub-Step 7.4: Final Refactor & Documentation

**Goal**: Clean code and document project

**Process**:
1. Final code refactoring pass
2. Remove unused code
3. Add code comments where needed
4. Update README with setup instructions
5. Document any known issues

**Deliverables**:
- Clean, refactored codebase
- Updated README.md
- Test coverage report
- Project ready for use

---

### Step 1.2: User Authentication with Devise
**Goal**: Implement user registration and login

**Tasks**:
1. Install and configure Devise
   ```bash
   rails generate devise:install
   rails generate devise User
   ```

2. Add username to User model
   ```bash
   rails generate migration AddUsernameToUsers username:string
   ```
   - Edit migration to add unique index on username
   - Add validation in User model: unique, 3-15 characters, alphanumeric + underscores
   ```ruby
   validates :username, presence: true, uniqueness: { case_sensitive: false },
                        length: { minimum: 3, maximum: 15 },
                        format: { with: /\A[a-zA-Z0-9_]+\z/ }
   ```

3. Generate and customize Devise views
   ```bash
   rails generate devise:views
   ```
   - Update `app/views/devise/registrations/new.html.erb` to include username field
   - Update `app/controllers/application_controller.rb` to permit username parameter
   ```ruby
   before_action :configure_permitted_parameters, if: :devise_controller?

   protected

   def configure_permitted_parameters
     devise_parameter_sanitizer.permit(:sign_up, keys: [:username])
     devise_parameter_sanitizer.permit(:account_update, keys: [:username])
   end
   ```

4. Run migrations
   ```bash
   rails db:migrate
   ```

**Models Created**:
- `User` (email, encrypted_password, username, created_at, updated_at)

**Files Created/Modified**:
- `app/models/user.rb`
- `db/migrate/XXXXXX_devise_create_users.rb`
- `db/migrate/XXXXXX_add_username_to_users.rb`
- `app/views/devise/**/*`
- `app/controllers/application_controller.rb`
- `config/initializers/devise.rb`
- `config/routes.rb`

**Verification**:
- Start server: `rails s`
- Visit http://localhost:3000/users/sign_up
- Register new user with username
- Login/logout works
- Username validation works

---

### Step 1.3: User Profile Pages
**Goal**: Display user profiles

**Tasks**:
1. Create Users controller
   ```bash
   rails generate controller Users show
   ```

2. Implement show action
   ```ruby
   def show
     @user = User.find_by!(username: params[:username])
     @tweets = @user.tweets.order(created_at: :desc).page(params[:page])
   end
   ```

3. Create profile view
   - Display username, email, join date
   - Show user's tweet count
   - Show follower/following counts (will add later)

4. Add route for user profiles
   ```ruby
   get '/:username', to: 'users#show', as: :user_profile, constraints: { username: /[a-zA-Z0-9_]+/ }
   ```

**Controllers Created**:
- `UsersController` (show)

**Files Created/Modified**:
- `app/controllers/users_controller.rb`
- `app/views/users/show.html.erb`
- `config/routes.rb`

**Verification**:
- Visit `http://localhost:3000/@username`
- Profile displays basic info

---

## PHASE 2: TWEET FUNCTIONALITY

### Step 2.1: Tweet Model & Creation
**Goal**: Create tweets with character limit

**Tasks**:
1. Generate Tweet model
   ```bash
   rails generate model Tweet user:references content:text
   rails db:migrate
   ```

2. Add validations to Tweet model
   ```ruby
   class Tweet < ApplicationRecord
     belongs_to :user

     validates :content, presence: true, length: { maximum: 280 }

     default_scope { order(created_at: :desc) }
   end
   ```

3. Add association to User model
   ```ruby
   has_many :tweets, dependent: :destroy
   ```

**Models Created**:
- `Tweet` (id, user_id, content, created_at, updated_at)

**Files Created/Modified**:
- `app/models/tweet.rb`
- `app/models/user.rb`
- `db/migrate/XXXXXX_create_tweets.rb`

**Verification**:
- Rails console: `User.first.tweets.create(content: "Hello world!")`
- Tweet is created and associated with user

---

### Step 2.2: Tweet Composition & Display
**Goal**: UI for creating and viewing tweets

**Tasks**:
1. Create Tweets controller
   ```bash
   rails generate controller Tweets index create show destroy
   ```

2. Implement controller actions
   ```ruby
   class TweetsController < ApplicationController
     before_action :authenticate_user!, except: [:index, :show]
     before_action :set_tweet, only: [:show, :destroy]
     before_action :authorize_user!, only: [:destroy]

     def index
       @tweets = Tweet.includes(:user).page(params[:page]).per(25)
       @tweet = Tweet.new if user_signed_in?
     end

     def create
       @tweet = current_user.tweets.build(tweet_params)
       if @tweet.save
         redirect_to root_path, notice: 'Tweet posted!'
       else
         @tweets = Tweet.includes(:user).page(params[:page]).per(25)
         render :index
       end
     end

     def show
       # @tweet set by before_action
     end

     def destroy
       @tweet.destroy
       redirect_to root_path, notice: 'Tweet deleted.'
     end

     private

     def set_tweet
       @tweet = Tweet.find(params[:id])
     end

     def authorize_user!
       unless @tweet.user == current_user
         redirect_to root_path, alert: 'Not authorized.'
       end
     end

     def tweet_params
       params.require(:tweet).permit(:content)
     end
   end
   ```

3. Create tweet composition form
   - Text area for content
   - Character counter using Stimulus
   - Submit button

4. Create Stimulus controller for character counter
   ```bash
   rails generate stimulus character_counter
   ```

   ```javascript
   // app/javascript/controllers/character_counter_controller.js
   import { Controller } from "@hotwired/stimulus"

   export default class extends Controller {
     static targets = ["input", "counter", "submit"]
     static values = { max: { type: Number, default: 280 } }

     connect() {
       this.updateCount()
     }

     updateCount() {
       const length = this.inputTarget.value.length
       const remaining = this.maxValue - length

       this.counterTarget.textContent = remaining
       this.counterTarget.classList.toggle("text-red-500", remaining < 0)
       this.submitTarget.disabled = length === 0 || remaining < 0
     }
   }
   ```

5. Create tweet display partial
   - Show username (linked to profile), content, timestamp
   - Delete button (only for own tweets)

6. Set up routes
   ```ruby
   root 'tweets#index'
   resources :tweets, only: [:index, :create, :show, :destroy]
   ```

**Controllers Created**:
- `TweetsController`

**Files Created/Modified**:
- `app/controllers/tweets_controller.rb`
- `app/views/tweets/index.html.erb`
- `app/views/tweets/show.html.erb`
- `app/views/tweets/_form.html.erb`
- `app/views/tweets/_tweet.html.erb`
- `app/javascript/controllers/character_counter_controller.js`
- `app/helpers/tweets_helper.rb`
- `config/routes.rb`

**Verification**:
- Visit http://localhost:3000
- Post a tweet
- Character counter updates in real-time
- Tweet appears in timeline
- Delete own tweet works
- Cannot delete other users' tweets

---

## PHASE 3: FOLLOW/FOLLOWER SYSTEM

### Step 3.1: Relationship Model
**Goal**: Create follow/unfollow functionality

**Tasks**:
1. Generate Relationship model
   ```bash
   rails generate model Relationship follower:references followed:references
   ```

2. Edit migration to add indexes
   ```ruby
   class CreateRelationships < ActiveRecord::Migration[8.1]
     def change
       create_table :relationships do |t|
         t.references :follower, null: false, foreign_key: { to_table: :users }
         t.references :followed, null: false, foreign_key: { to_table: :users }
         t.timestamps
       end

       add_index :relationships, [:follower_id, :followed_id], unique: true
     end
   end
   ```

3. Add validations to Relationship model
   ```ruby
   class Relationship < ApplicationRecord
     belongs_to :follower, class_name: 'User'
     belongs_to :followed, class_name: 'User'

     validates :follower_id, presence: true
     validates :followed_id, presence: true
     validates :follower_id, uniqueness: { scope: :followed_id }
     validate :cannot_follow_self

     private

     def cannot_follow_self
       errors.add(:followed_id, "can't follow yourself") if follower_id == followed_id
     end
   end
   ```

4. Add associations to User model
   ```ruby
   # Followers/following
   has_many :active_relationships, class_name: 'Relationship',
                                   foreign_key: 'follower_id',
                                   dependent: :destroy
   has_many :passive_relationships, class_name: 'Relationship',
                                    foreign_key: 'followed_id',
                                    dependent: :destroy

   has_many :following, through: :active_relationships, source: :followed
   has_many :followers, through: :passive_relationships, source: :follower

   # Helper methods
   def follow(other_user)
     active_relationships.create(followed: other_user)
   end

   def unfollow(other_user)
     active_relationships.find_by(followed: other_user)&.destroy
   end

   def following?(other_user)
     following.include?(other_user)
   end
   ```

5. Run migrations
   ```bash
   rails db:migrate
   ```

**Models Created**:
- `Relationship` (follower_id, followed_id)

**Files Modified**:
- `app/models/relationship.rb`
- `app/models/user.rb`
- `db/migrate/XXXXXX_create_relationships.rb`

**Verification**:
- Rails console test:
  ```ruby
  user1 = User.first
  user2 = User.last
  user1.follow(user2)
  user1.following?(user2) # => true
  user1.unfollow(user2)
  user1.following?(user2) # => false
  ```

---

### Step 3.2: Follow/Unfollow UI
**Goal**: Add buttons and pages for following

**Tasks**:
1. Create Relationships controller
   ```bash
   rails generate controller Relationships create destroy
   ```

   ```ruby
   class RelationshipsController < ApplicationController
     before_action :authenticate_user!

     def create
       @user = User.find(params[:followed_id])
       current_user.follow(@user)
       respond_to do |format|
         format.html { redirect_to user_profile_path(@user.username) }
         format.turbo_stream
       end
     end

     def destroy
       relationship = Relationship.find(params[:id])
       @user = relationship.followed
       relationship.destroy
       respond_to do |format|
         format.html { redirect_to user_profile_path(@user.username) }
         format.turbo_stream
       end
     end
   end
   ```

2. Add routes
   ```ruby
   resources :relationships, only: [:create, :destroy]
   ```

3. Create follow button partial
   ```erb
   <!-- app/views/relationships/_follow_button.html.erb -->
   <%= turbo_frame_tag "follow_button_#{user.id}" do %>
     <% if current_user.following?(user) %>
       <% relationship = current_user.active_relationships.find_by(followed: user) %>
       <%= button_to "Following", relationship_path(relationship),
           method: :delete,
           class: "btn btn-secondary",
           data: { turbo_frame: "follow_button_#{user.id}" } %>
     <% else %>
       <%= button_to "Follow", relationships_path(followed_id: user.id),
           class: "btn btn-primary",
           data: { turbo_frame: "follow_button_#{user.id}" } %>
     <% end %>
   <% end %>
   ```

4. Update user profile to show follow button
   - Only show if viewing another user's profile
   - Display follower/following counts

5. Add counter caches for performance
   ```bash
   rails generate migration AddCountersToUsers followers_count:integer following_count:integer
   ```

   Edit migration:
   ```ruby
   def change
     add_column :users, :followers_count, :integer, default: 0
     add_column :users, :following_count, :integer, default: 0
   end
   ```

   Update Relationship model:
   ```ruby
   belongs_to :follower, class_name: 'User', counter_cache: :following_count
   belongs_to :followed, class_name: 'User', counter_cache: :followers_count
   ```

6. Add followers/following pages to UsersController
   ```ruby
   def followers
     @user = User.find_by!(username: params[:username])
     @users = @user.followers.page(params[:page])
     render :connections
   end

   def following
     @user = User.find_by!(username: params[:username])
     @users = @user.following.page(params[:page])
     render :connections
   end
   ```

7. Add routes for followers/following pages
   ```ruby
   get '/:username/followers', to: 'users#followers', as: :user_followers, constraints: { username: /[a-zA-Z0-9_]+/ }
   get '/:username/following', to: 'users#following', as: :user_following, constraints: { username: /[a-zA-Z0-9_]+/ }
   ```

**Controllers Created**:
- `RelationshipsController` (create, destroy)

**Files Created/Modified**:
- `app/controllers/relationships_controller.rb`
- `app/controllers/users_controller.rb`
- `app/views/relationships/_follow_button.html.erb`
- `app/views/users/connections.html.erb`
- `app/views/users/show.html.erb`
- `db/migrate/XXXXXX_add_counters_to_users.rb`
- `config/routes.rb`

**Verification**:
- Visit another user's profile
- Click "Follow" button
- Button changes to "Following" without page reload (Turbo)
- Follower count increases
- Visit followers/following pages
- Unfollow works

---

### Step 3.3: Timeline with Followed Users
**Goal**: Show tweets from followed users in timeline

**Tasks**:
1. Update TweetsController#index to show followed tweets
   ```ruby
   def index
     if user_signed_in?
       # Show tweets from current user and followed users
       followed_ids = current_user.following.pluck(:id)
       @tweets = Tweet.where(user_id: [current_user.id, *followed_ids])
                      .includes(:user)
                      .page(params[:page])
                      .per(25)
       @tweet = Tweet.new
     else
       # Show all tweets for guests
       @tweets = Tweet.includes(:user).page(params[:page]).per(25)
     end
   end
   ```

2. Optional: Create separate "Home" and "Explore" tabs
   - Home: Tweets from followed users
   - Explore: All tweets

**Files Modified**:
- `app/controllers/tweets_controller.rb`
- `app/views/tweets/index.html.erb`

**Verification**:
- Follow a user
- Their tweets appear in your timeline
- Unfollow user
- Their tweets disappear from timeline

---

## PHASE 4: HASHTAG & MENTION PARSING

### Step 4.1: Hashtag System
**Goal**: Parse and link hashtags in tweets

**Tasks**:
1. Create Hashtag and TweetHashtag models
   ```bash
   rails generate model Hashtag name:string
   rails generate model TweetHashtag tweet:references hashtag:references
   ```

2. Edit Hashtag migration
   ```ruby
   class CreateHashtags < ActiveRecord::Migration[8.1]
     def change
       create_table :hashtags do |t|
         t.string :name, null: false
         t.timestamps
       end

       add_index :hashtags, :name, unique: true
     end
   end
   ```

3. Edit TweetHashtag migration
   ```ruby
   class CreateTweetHashtags < ActiveRecord::Migration[8.1]
     def change
       create_table :tweet_hashtags do |t|
         t.references :tweet, null: false, foreign_key: true
         t.references :hashtag, null: false, foreign_key: true
         t.timestamps
       end

       add_index :tweet_hashtags, [:tweet_id, :hashtag_id], unique: true
     end
   end
   ```

4. Add validations and associations
   ```ruby
   # app/models/hashtag.rb
   class Hashtag < ApplicationRecord
     has_many :tweet_hashtags, dependent: :destroy
     has_many :tweets, through: :tweet_hashtags

     validates :name, presence: true, uniqueness: { case_sensitive: false }

     before_validation :downcase_name

     private

     def downcase_name
       self.name = name.downcase if name.present?
     end
   end

   # app/models/tweet_hashtag.rb
   class TweetHashtag < ApplicationRecord
     belongs_to :tweet
     belongs_to :hashtag
   end

   # Add to app/models/tweet.rb
   has_many :tweet_hashtags, dependent: :destroy
   has_many :hashtags, through: :tweet_hashtags

   after_create :parse_hashtags_and_mentions
   ```

5. Create TweetParserService
   ```ruby
   # app/services/tweet_parser_service.rb
   class TweetParserService
     def initialize(tweet)
       @tweet = tweet
     end

     def parse
       parse_hashtags
       parse_mentions
     end

     private

     def parse_hashtags
       hashtag_names = @tweet.content.scan(/#(\w+)/).flatten.uniq

       hashtag_names.each do |name|
         hashtag = Hashtag.find_or_create_by(name: name.downcase)
         @tweet.hashtags << hashtag unless @tweet.hashtags.include?(hashtag)
       end
     end

     def parse_mentions
       usernames = @tweet.content.scan(/@(\w+)/).flatten.uniq

       usernames.each do |username|
         user = User.find_by(username: username)
         next unless user

         Mention.create(tweet: @tweet, user: user)
       end
     end
   end
   ```

6. Add callback to Tweet model
   ```ruby
   after_create :parse_content

   private

   def parse_content
     TweetParserService.new(self).parse
   end
   ```

7. Create helper to linkify hashtags
   ```ruby
   # app/helpers/tweets_helper.rb
   module TweetsHelper
     def linkify_content(content)
       # Linkify hashtags
       content = content.gsub(/#(\w+)/) do |match|
         hashtag = $1
         link_to match, hashtag_path(hashtag), class: "text-blue-500 hover:underline"
       end

       # Linkify mentions
       content = content.gsub(/@(\w+)/) do |match|
         username = $1
         if User.exists?(username: username)
           link_to match, user_profile_path(username), class: "text-blue-500 hover:underline"
         else
           match
         end
       end

       simple_format(content, {}, sanitize: true)
     end
   end
   ```

8. Create Hashtags controller
   ```bash
   rails generate controller Hashtags show
   ```

   ```ruby
   class HashtagsController < ApplicationController
     def show
       @hashtag = Hashtag.find_by!(name: params[:id].downcase)
       @tweets = @hashtag.tweets.includes(:user).page(params[:page]).per(25)
     end
   end
   ```

9. Add route
   ```ruby
   get '/hashtags/:id', to: 'hashtags#show', as: :hashtag
   ```

**Models Created**:
- `Hashtag` (name)
- `TweetHashtag` (tweet_id, hashtag_id)

**Services Created**:
- `TweetParserService`

**Controllers Created**:
- `HashtagsController` (show)

**Files Created/Modified**:
- `app/models/hashtag.rb`
- `app/models/tweet_hashtag.rb`
- `app/models/tweet.rb`
- `app/services/tweet_parser_service.rb`
- `app/helpers/tweets_helper.rb`
- `app/controllers/hashtags_controller.rb`
- `app/views/hashtags/show.html.erb`
- `db/migrate/XXXXXX_create_hashtags.rb`
- `db/migrate/XXXXXX_create_tweet_hashtags.rb`

**Verification**:
- Post tweet: "Hello #world from #rails!"
- Hashtags are clickable
- Click #world → see all tweets with #world
- Hashtag records created in database

---

### Step 4.2: Mention System
**Goal**: Parse and link user mentions

**Tasks**:
1. Create Mention model
   ```bash
   rails generate model Mention tweet:references user:references
   ```

2. Edit migration
   ```ruby
   class CreateMentions < ActiveRecord::Migration[8.1]
     def change
       create_table :mentions do |t|
         t.references :tweet, null: false, foreign_key: true
         t.references :user, null: false, foreign_key: true
         t.timestamps
       end

       add_index :mentions, [:tweet_id, :user_id], unique: true
     end
   end
   ```

3. Add associations
   ```ruby
   # app/models/mention.rb
   class Mention < ApplicationRecord
     belongs_to :tweet
     belongs_to :user
   end

   # Add to app/models/tweet.rb
   has_many :mentions, dependent: :destroy
   has_many :mentioned_users, through: :mentions, source: :user

   # Add to app/models/user.rb
   has_many :mentions, dependent: :destroy
   has_many :tweets_mentioned_in, through: :mentions, source: :tweet
   ```

4. TweetParserService already handles mentions (from Step 4.1)

**Models Created**:
- `Mention` (tweet_id, user_id)

**Files Created/Modified**:
- `app/models/mention.rb`
- `app/models/tweet.rb`
- `app/models/user.rb`
- `db/migrate/XXXXXX_create_mentions.rb`

**Verification**:
- Post tweet: "Hey @username, check this out!"
- Mention is clickable
- Click @username → goes to user profile
- Mention record created in database

---

## PHASE 5: LIKE SYSTEM

### Step 5.1: Like Model & Functionality
**Goal**: Like/unlike tweets

**Tasks**:
1. Create Like model
   ```bash
   rails generate model Like user:references tweet:references
   ```

2. Edit migration
   ```ruby
   class CreateLikes < ActiveRecord::Migration[8.1]
     def change
       create_table :likes do |t|
         t.references :user, null: false, foreign_key: true
         t.references :tweet, null: false, foreign_key: true
         t.timestamps
       end

       add_index :likes, [:user_id, :tweet_id], unique: true
     end
   end
   ```

3. Add counter cache migration
   ```bash
   rails generate migration AddLikesCountToTweets likes_count:integer
   ```

   ```ruby
   def change
     add_column :tweets, :likes_count, :integer, default: 0
   end
   ```

4. Add validations and associations
   ```ruby
   # app/models/like.rb
   class Like < ApplicationRecord
     belongs_to :user
     belongs_to :tweet, counter_cache: true

     validates :user_id, uniqueness: { scope: :tweet_id }
   end

   # Add to app/models/tweet.rb
   has_many :likes, dependent: :destroy
   has_many :liked_by_users, through: :likes, source: :user

   # Add to app/models/user.rb
   has_many :likes, dependent: :destroy
   has_many :liked_tweets, through: :likes, source: :tweet

   def liked?(tweet)
     liked_tweets.include?(tweet)
   end
   ```

5. Create Likes controller
   ```bash
   rails generate controller Likes create destroy
   ```

   ```ruby
   class LikesController < ApplicationController
     before_action :authenticate_user!

     def create
       @tweet = Tweet.find(params[:tweet_id])
       @like = current_user.likes.build(tweet: @tweet)

       if @like.save
         respond_to do |format|
           format.html { redirect_to root_path }
           format.turbo_stream
         end
       end
     end

     def destroy
       @like = current_user.likes.find(params[:id])
       @tweet = @like.tweet
       @like.destroy

       respond_to do |format|
         format.html { redirect_to root_path }
         format.turbo_stream
       end
     end
   end
   ```

6. Add routes
   ```ruby
   resources :likes, only: [:create, :destroy]
   ```

7. Create like button partial
   ```erb
   <!-- app/views/likes/_like_button.html.erb -->
   <%= turbo_frame_tag "like_button_#{tweet.id}" do %>
     <div class="flex items-center gap-2">
       <% if user_signed_in? && current_user.liked?(tweet) %>
         <% like = current_user.likes.find_by(tweet: tweet) %>
         <%= button_to like_path(like),
             method: :delete,
             class: "btn-icon text-red-500",
             data: { turbo_frame: "like_button_#{tweet.id}" } do %>
           ❤️ <%= tweet.likes_count %>
         <% end %>
       <% else %>
         <%= button_to likes_path(tweet_id: tweet.id),
             class: "btn-icon",
             data: { turbo_frame: "like_button_#{tweet.id}" } do %>
           🤍 <%= tweet.likes_count %>
         <% end %>
       <% end %>
     </div>
   <% end %>
   ```

8. Add Turbo Stream responses
   ```erb
   <!-- app/views/likes/create.turbo_stream.erb -->
   <%= turbo_stream.replace "like_button_#{@tweet.id}" do %>
     <%= render 'likes/like_button', tweet: @tweet %>
   <% end %>

   <!-- app/views/likes/destroy.turbo_stream.erb -->
   <%= turbo_stream.replace "like_button_#{@tweet.id}" do %>
     <%= render 'likes/like_button', tweet: @tweet %>
   <% end %>
   ```

**Models Created**:
- `Like` (user_id, tweet_id)

**Controllers Created**:
- `LikesController` (create, destroy)

**Files Created/Modified**:
- `app/models/like.rb`
- `app/models/tweet.rb`
- `app/models/user.rb`
- `app/controllers/likes_controller.rb`
- `app/views/likes/_like_button.html.erb`
- `app/views/likes/create.turbo_stream.erb`
- `app/views/likes/destroy.turbo_stream.erb`
- `db/migrate/XXXXXX_create_likes.rb`
- `db/migrate/XXXXXX_add_likes_count_to_tweets.rb`

**Verification**:
- Like a tweet → heart turns red
- Unlike a tweet → heart turns white
- Like count updates without page reload
- Like persists across page refreshes

---

## PHASE 6: SETTINGS & PREFERENCES

### Step 6.1: User Settings
**Goal**: Allow users to update profile information

**Tasks**:
1. Add profile fields to User model
   ```bash
   rails generate migration AddProfileFieldsToUsers bio:text location:string website:string
   ```

2. Add validations to User model
   ```ruby
   validates :bio, length: { maximum: 160 }
   validates :website, format: { with: URI::DEFAULT_PARSER.make_regexp, allow_blank: true }
   ```

3. Create Settings controller
   ```bash
   rails generate controller Settings edit update
   ```

   ```ruby
   class SettingsController < ApplicationController
     before_action :authenticate_user!

     def edit
       @user = current_user
     end

     def update
       @user = current_user
       if @user.update(user_params)
         redirect_to user_profile_path(@user.username), notice: 'Settings updated!'
       else
         render :edit
       end
     end

     private

     def user_params
       params.require(:user).permit(:bio, :location, :website)
     end
   end
   ```

4. Create settings view
   - Form to edit bio, location, website
   - Link to Devise password change

5. Add routes
   ```ruby
   get '/settings', to: 'settings#edit', as: :settings
   patch '/settings', to: 'settings#update'
   ```

**Controllers Created**:
- `SettingsController` (edit, update)

**Files Created/Modified**:
- `app/controllers/settings_controller.rb`
- `app/views/settings/edit.html.erb`
- `app/models/user.rb`
- `db/migrate/XXXXXX_add_profile_fields_to_users.rb`
- `config/routes.rb`

**Verification**:
- Visit /settings
- Update bio, location, website
- Changes appear on profile
- Validation works (bio max 160 chars)

---

## PHASE 7: UI POLISH & TESTING

### Step 7.1: Layout & Navigation
**Goal**: Professional UI with Tailwind CSS

**Tasks**:
1. Create application layout with header and navigation
   ```erb
   <!-- app/views/layouts/application.html.erb -->
   <!DOCTYPE html>
   <html>
     <head>
       <title>Twitter Clone</title>
       <%= csrf_meta_tags %>
       <%= csp_meta_tag %>
       <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
       <%= javascript_importmap_tags %>
     </head>

     <body class="bg-gray-100">
       <%= render 'layouts/header' %>

       <div class="container mx-auto px-4 py-8">
         <div class="flex gap-8">
           <aside class="w-64">
             <%= render 'layouts/sidebar' %>
           </aside>

           <main class="flex-1">
             <%= render 'layouts/flash' %>
             <%= yield %>
           </main>
         </div>
       </div>
     </body>
   </html>
   ```

2. Create header partial
   - Logo/site name
   - Search bar (placeholder)
   - User menu (Profile, Settings, Logout)

3. Create sidebar partial
   - Home link
   - Profile link
   - Settings link
   - Logout link

4. Style tweet cards, buttons, forms with Tailwind

5. Make responsive for mobile
   - Sidebar collapses on small screens
   - Single column layout on mobile

**Files Created/Modified**:
- `app/views/layouts/application.html.erb`
- `app/views/layouts/_header.html.erb`
- `app/views/layouts/_sidebar.html.erb`
- `app/views/layouts/_flash.html.erb`
- All view files (add Tailwind classes)

**Verification**:
- UI looks professional
- Responsive on different screen sizes
- Navigation works

---

### Step 7.2: Basic Testing
**Goal**: Ensure core functionality works

**Tasks**:
1. Write model tests
   ```ruby
   # test/models/user_test.rb
   test "should not save user without username" do
     user = User.new(email: "test@example.com", password: "password")
     assert_not user.save
   end

   test "should follow and unfollow users" do
     user1 = users(:one)
     user2 = users(:two)

     assert_not user1.following?(user2)
     user1.follow(user2)
     assert user1.following?(user2)
     user1.unfollow(user2)
     assert_not user1.following?(user2)
   end
   ```

2. Write controller tests for main actions

3. Create test fixtures

4. Manual testing checklist:
   - [ ] Register new user
   - [ ] Login/logout
   - [ ] Post tweet with hashtag and mention
   - [ ] Follow/unfollow user
   - [ ] Like/unlike tweet
   - [ ] Delete own tweet
   - [ ] Update settings
   - [ ] View hashtag page
   - [ ] View user profile

**Files Created**:
- `test/models/user_test.rb`
- `test/models/tweet_test.rb`
- `test/models/relationship_test.rb`
- `test/models/like_test.rb`
- `test/controllers/**/*_test.rb`

**Verification**:
- Run `rails test`
- All tests pass
- Manual testing checklist complete

---

## SUMMARY

### Final Feature List
1. ✅ User registration with username
2. ✅ Authentication (login/logout)
3. ✅ User profiles with bio, location, website
4. ✅ Tweet composition (280 char limit with live counter)
5. ✅ Tweet display and deletion
6. ✅ **Follow/unfollow users**
7. ✅ **Timeline showing followed users' tweets**
8. ✅ **Follower/following counts and pages**
9. ✅ Like/unlike tweets
10. ✅ Hashtag parsing and linking
11. ✅ Mention parsing and linking
12. ✅ User settings
13. ✅ Responsive UI with Tailwind CSS

### Models & Database Schema
```
Users
- id, email, username, encrypted_password
- bio, location, website
- followers_count, following_count
- timestamps

Tweets
- id, user_id, content
- likes_count
- timestamps

Relationships
- id, follower_id, followed_id
- timestamps

Likes
- id, user_id, tweet_id
- timestamps

Hashtags
- id, name
- timestamps

TweetHashtags
- id, tweet_id, hashtag_id
- timestamps

Mentions
- id, tweet_id, user_id
- timestamps
```

### Technology Stack (Single Laptop Optimized)
- **Backend**: Ruby 3.3+, Rails 8.1.2
- **Database**: SQLite3 (perfect for local development)
- **Authentication**: Devise
- **Frontend**: Hotwire (Turbo + Stimulus)
- **CSS**: Tailwind CSS
- **Pagination**: Kaminari
- **Background Jobs**: Solid Queue (built into Rails 8)
- **No external services needed**: Everything runs in one Rails process

### Project Structure
```
twitter-project/
├── app/
│   ├── models/
│   │   ├── user.rb
│   │   ├── tweet.rb
│   │   ├── relationship.rb
│   │   ├── like.rb
│   │   ├── hashtag.rb
│   │   ├── tweet_hashtag.rb
│   │   └── mention.rb
│   ├── controllers/
│   │   ├── tweets_controller.rb
│   │   ├── users_controller.rb
│   │   ├── relationships_controller.rb
│   │   ├── likes_controller.rb
│   │   ├── hashtags_controller.rb
│   │   └── settings_controller.rb
│   ├── services/
│   │   └── tweet_parser_service.rb
│   ├── views/
│   │   ├── layouts/
│   │   ├── tweets/
│   │   ├── users/
│   │   ├── relationships/
│   │   ├── likes/
│   │   ├── hashtags/
│   │   └── settings/
│   ├── helpers/
│   │   └── tweets_helper.rb
│   └── javascript/
│       └── controllers/
│           └── character_counter_controller.js
├── db/
│   ├── migrate/
│   └── schema.rb
├── test/
└── config/
```

### Estimated Timeline
- **Phase 1** (Setup & Auth): 1-2 days
- **Phase 2** (Tweets): 1-2 days
- **Phase 3** (Follow System): 2-3 days
- **Phase 4** (Hashtags & Mentions): 2-3 days
- **Phase 5** (Likes): 1 day
- **Phase 6** (Settings): 1 day
- **Phase 7** (UI & Testing): 2-3 days

**Total**: ~2-3 weeks for complete implementation

### Development Workflow
1. Start server: `rails s`
2. Visit: http://localhost:3000
3. All data stored in SQLite database file (`db/development.sqlite3`)
4. Run tests: `rails test`
5. Reset database: `rails db:reset`

### Why This Works Great on a Single Laptop
✅ **No external dependencies**: SQLite, Solid Queue, file storage all built-in
✅ **Low memory usage**: ~200-300 MB RAM for Rails server
✅ **Fast development**: No Docker, no complex setup
✅ **Easy to reset**: `rails db:reset` gives you a fresh start
✅ **Portable**: Entire project in one folder, easy to backup/move

### End-to-End Verification
```bash
# 1. Setup
bundle install
rails db:create db:migrate

# 2. Start server
rails s

# 3. Test workflow
# - Register at http://localhost:3000/users/sign_up
# - Post tweet: "Hello #world from @someone!"
# - Follow another user
# - Like a tweet
# - View followed users' tweets in timeline
# - Update settings
# - Verify everything persists after logout/login

# 4. Run tests
rails test
```

## DESIGN QUICK REFERENCE

**For all UI design decisions, consult [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md)**

### ChirpFlow 2.0 Checklist
- [ ] **Brutal borders** - 3-4px solid borders on all cards/buttons
- [ ] **Offset shadows** - 8px 8px brutal shadows (no soft blurs)
- [ ] **Unified palette** - Coral/purple/green/yellow/teal/sage colors
- [ ] **Bounce animations** - Use `cubic-bezier(0.34, 1.56, 0.64, 1)` easing
- [ ] **Lift hover effects** - `translate(-2px, -2px)` on interactive elements
- [ ] **Emoji icons** - Use emoji instead of icon fonts
- [ ] **Georgia serif** - For headings and display text
- [ ] **Noise texture** - 3-5% opacity overlay on backgrounds

### Quick Design Don'ts
- ❌ Soft/gradient shadows (use brutal offset shadows only)
- ❌ Plain flat designs (add borders, shadows, depth)
- ❌ Generic styles (follow ChirpFlow specifications)
- ❌ Twitter blue (use teal #0d7377 or other brand colors)

### Quick Design Dos
- ✅ Consult UI_DESIGN_PLAN.md for component specifications
- ✅ Use CSS variables from ChirpFlow design system
- ✅ Follow layout structure (280px sidebar on desktop)
- ✅ Test responsive behavior (mobile hamburger menu)

---

## IMPLEMENTATION SUMMARY

### Development Workflow Per Feature

Each feature follows this cycle:

1. **UI Design & Build** (frontend-design + Playwright)
   - Create mockups and designs
   - Build interactive prototypes
   - Iterate until satisfied

2. **Backend Implementation** (ruby-rails-developer agent)
   - Implement models, controllers, services
   - Connect to frontend
   - Follow SOLID/DRY principles

3. **Intermittent Testing**
   - Test as you build
   - Verify functionality
   - Catch issues early

4. **Refactor & Verify**
   - Clean up code
   - Check test coverage (>80% goal)
   - Verify scope compliance
   - Repeat if needed

### Final Database Schema

```
Users
- id, email, encrypted_password, username
- bio, location, website
- followers_count, following_count
- created_at, updated_at

Tweets
- id, user_id, content
- likes_count
- created_at, updated_at

Relationships
- id, follower_id, followed_id
- created_at, updated_at

Likes
- id, user_id, tweet_id
- created_at, updated_at

Hashtags
- id, name
- created_at, updated_at

TweetHashtags
- id, tweet_id, hashtag_id
- created_at, updated_at

Mentions
- id, tweet_id, user_id
- created_at, updated_at
```

### Project Structure

```
twitter-project/
├── app/
│   ├── models/
│   │   ├── user.rb
│   │   ├── tweet.rb
│   │   ├── relationship.rb
│   │   ├── like.rb
│   │   ├── hashtag.rb
│   │   ├── tweet_hashtag.rb
│   │   └── mention.rb
│   ├── controllers/
│   │   ├── tweets_controller.rb
│   │   ├── users_controller.rb
│   │   ├── relationships_controller.rb
│   │   ├── likes_controller.rb
│   │   ├── hashtags_controller.rb
│   │   └── settings_controller.rb
│   ├── services/
│   │   └── tweet_parser_service.rb
│   ├── views/
│   │   ├── layouts/
│   │   ├── tweets/
│   │   ├── users/
│   │   ├── settings/
│   │   └── hashtags/
│   ├── helpers/
│   │   └── tweets_helper.rb
│   └── javascript/
│       └── controllers/
│           └── character_counter_controller.js
├── db/
│   ├── migrate/
│   └── schema.rb
├── test/
│   ├── models/
│   ├── controllers/
│   └── integration/
└── IMPLEMENTATION_PLAN.md (this file)
```

### Core Features Checklist

- [ ] **Phase 0**: Project initialization
- [ ] **Phase 1**: User authentication & profiles
  - [ ] UI design & build
  - [ ] Backend implementation
  - [ ] Testing & refactoring
- [ ] **Phase 2**: Tweet composition & display
  - [ ] UI design & build
  - [ ] Backend implementation
  - [ ] Testing & refactoring
- [ ] **Phase 3**: Follow/follower system
  - [ ] UI design & build
  - [ ] Backend implementation
  - [ ] Timeline integration
  - [ ] Testing & refactoring
- [ ] **Phase 4**: Hashtag & mention parsing
  - [ ] UI design & build
  - [ ] Hashtag backend
  - [ ] Mention backend
  - [ ] Testing & refactoring
- [ ] **Phase 5**: Like system
  - [ ] UI design & build
  - [ ] Backend implementation
  - [ ] Testing & refactoring
- [ ] **Phase 6**: Settings & preferences
  - [ ] UI design & build
  - [ ] Backend implementation
  - [ ] Testing & refactoring
- [ ] **Phase 7**: Final polish & comprehensive testing
  - [ ] Layout & navigation
  - [ ] UI consistency
  - [ ] Full test suite
  - [ ] Documentation

### Estimated Timeline

- **Phase 0**: 0.5 days
- **Phase 1**: 3-4 days (UI + Backend + Testing)
- **Phase 2**: 2-3 days
- **Phase 3**: 3-4 days
- **Phase 4**: 3-4 days
- **Phase 5**: 1-2 days
- **Phase 6**: 1-2 days
- **Phase 7**: 2-3 days

**Total**: ~2-3 weeks with UI-first approach

### Tools & Agents Used

1. **UI_DESIGN_PLAN.md**: ChirpFlow 2.0 design system specification (reference for all visual design)
2. **frontend-design plugin**: Creating UI components following the design system
3. **Playwright**: Building and testing UI components interactively
4. **ruby-rails-developer agent**: Implementing backend following best practices
5. **Built-in Rails testing**: Model, controller, and integration tests

### Testing Strategy Summary

**CRITICAL APPROACH**: Cumulative Testing at Every Phase

This implementation plan emphasizes **comprehensive regression testing** at the end of each phase:

1. **Phase-Specific Tests**: Write tests for new features added in current phase
2. **Full Test Suite Execution**: Run `rails test` to execute ALL tests (not just new ones)
3. **Cumulative Manual Testing**: Test all features from Phase 1 through current phase
4. **Integration Verification**: Verify features work together correctly
5. **Regression Prevention**: Catch and fix any broken previous features immediately

**Why This Matters**:
- Prevents hidden regressions that compound over time
- Ensures features integrate correctly as they're added
- Catches issues early when they're easier to fix
- Provides confidence that the entire application works at each milestone
- Reduces debugging time at the end of the project

**Example**: At the end of Phase 3 (Follow System):
- Write tests for follow/unfollow functionality ✅
- Run full test suite including Phase 1 (auth) + Phase 2 (tweets) tests ✅
- Manually test: registration → login → post tweet → follow user → verify timeline ✅
- Verify all previous features still work correctly ✅

**Phase 7.3 is the final comprehensive test** where every single feature from every phase is tested together to ensure the complete application functions as expected.

### Success Criteria

At the end of implementation:

**Feature Completion**:
- ✅ All 10 core features working
- ✅ All features from Phases 1-6 fully functional
- ✅ No regressions in previously implemented features
- ✅ All features integrate correctly with each other

**Design & UI**:
- ✅ **ChirpFlow 2.0 design system** fully implemented per [UI_DESIGN_PLAN.md](UI_DESIGN_PLAN.md)
- ✅ **Visual consistency** across all pages (no jarring style transitions)
- ✅ **Brutal aesthetic**: 3-4px borders, offset shadows, vibrant colors
- ✅ **Unified color palette**: Coral/purple/green/yellow/teal consistently applied
- ✅ **Smooth animations** with bounce easing and lift effects
- ✅ **Responsive layout**: Desktop sidebar (280px), mobile drawer menu
- ✅ **UI verification**: Passes all checks in UI_DESIGN_PLAN.md verification section

**Testing & Quality**:
- ✅ **100% of automated tests pass** (`rails test` with 0 failures)
- ✅ **>80% test coverage** across entire codebase
- ✅ **All manual test checkpoints completed** (see Phase 7.3)
- ✅ **Comprehensive integration testing** completed
- ✅ **No console errors** in browser
- ✅ **No critical bugs** or broken features
- ✅ **All phases tested together** - cumulative functionality verified

**Code Quality & Performance**:
- ✅ Code follows SOLID/DRY principles
- ✅ No N+1 database queries
- ✅ Runs smoothly on single laptop
- ✅ Acceptable performance (<2 second page loads)
- ✅ All features within planned scope

**Documentation**:
- ✅ README.md updated with setup instructions
- ✅ Test coverage report generated
- ✅ Known issues documented (if any)
- ✅ Documentation complete

### Future Enhancements (Out of Scope)
These features can be added later:
- Retweets and quote tweets
- Replies and conversation threads
- Direct messaging
- Image/video uploads
- Real-time notifications
- Advanced search
- Profile pictures
- Tweet threading
- Trending topics
- Analytics

---

**This implementation plan delivers a fully functional Twitter clone using a UI-first development approach, ensuring both visual polish and robust backend functionality while running entirely on your laptop.**
