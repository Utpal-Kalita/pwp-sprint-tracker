PRD: AlgoQuest
A Gamified DSA Learning & Placement Preparation Platform

Version: 1.0
Product type: Personal-first web application, expandable into a multi-user product
Primary objective: Make daily DSA preparation consistent, engaging and measurable.

1. Product Overview

AlgoQuest is a gamified DSA learning platform that turns placement preparation into a structured daily journey.

It combines a DSA roadmap, video lectures, coding problems, revision scheduling, progress tracking and RPG-inspired rewards.

The central idea is simple:

Make opening the tracker every day feel worthwhile.

Most DSA trackers are essentially spreadsheets with checkboxes. AlgoQuest should feel more like a personal mission-control dashboard, where users know what to do today, can see how far they've progressed and have something to look forward to unlocking.

It should also connect daily learning with bigger ambitions: getting a tech job, building products, earning money and travelling the world.

2. Product Goals
Primary goals
Help users follow a structured DSA roadmap.
Encourage consistent daily study.
Track lectures, questions, attempts and revisions.
Make progress visible through gamification.
Reduce the friction of deciding what to study next.
Connect short-term learning with long-term ambitions.
Secondary goals
Support mobile and desktop equally.
Synchronise progress across devices.
Allow users to customise their roadmaps.
Keep the architecture ready for multiple users.
Eventually support publicly shareable profiles and progress.
Non-goals for V1
Becoming a full coding platform.
Hosting or executing code.
Replacing LeetCode or GeeksforGeeks.
Building a social network.
AI-generated explanations for every DSA problem.
Complicated multiplayer competitions.
3. Target Users
Primary user

A student or recent graduate preparing for software engineering placements.

Typical needs:

A structured DSA roadmap.
Video lectures and practice questions in one place.
Daily study targets.
Revision reminders.
Motivation to remain consistent.
Visibility into preparation progress.
Future users
Students preparing for internships.
Self-taught developers.
Career switchers.
People preparing for technical interviews.

The first version should be optimised for personal use, but its database and authentication architecture should support multiple users.

4. Product Design Philosophy

The application should combine three experiences.

Experience	Purpose
Developer Dashboard	Clean presentation of progress and tasks
RPG Progression	XP, levels, quests and achievements
Personal Vision Board	Connect daily effort with long-term ambitions
Visual direction

The design should feel like a modern developer tool rather than a children's game.

Recommended visual system:

Dark navy / charcoal background.
Blue or violet accent colours.
Clean typography.
Subtle borders and shadows.
Minimal animations.
Smooth progress indicators.
Carefully designed cards.
Responsive layouts.

Avoid:

Cartoon characters.
Excessive gradients and glowing effects.
Too many colours.
Unnecessary animations.
Cluttered dashboards.

The interface should remain readable and functional.

5. Application Structure

The application will have six primary sections.

Section	Purpose
Dashboard	Daily study command centre
Roadmap	Structured DSA learning journey
Problems	Question tracking and management
Revision	Spaced repetition and revision queue
Achievements	XP, levels, badges and records
Beyond the Code	Personal ambitions and vision board

Additional pages:

Analytics
Profile and settings
Authentication
Onboarding
6. Dashboard — The Daily Command Centre

The dashboard is the most important screen.

It should answer three questions immediately:

What should I do today?
How much progress have I made?
Why should I keep going?
6.1 Daily greeting

Display a personalised greeting.

Example:

Good morning, Utpal.

Your next milestone is closer than yesterday.

Current level: Level 5
Current streak: 7 days
Total XP: 2,450
Problems solved: 68
Patterns completed: 4/15

These values should be dynamically calculated.

6.2 Daily motivation card

Display one personalised motivational message each day.

The quote should not change whenever the page refreshes.

It should be selected based on the user's activity and progress.

Examples:

When the user misses a target:

You don't need a perfect streak. You need to start again today.

When struggling with a difficult topic:

Understanding one difficult problem is worth more than rushing through ten easy ones.

When making progress:

Every problem you solve is another piece of the engineer you're becoming.

When pursuing bigger ambitions:

New York is a destination. Today's DSA session is one small step towards it.

Quote categories:

Discipline
Ambition
Coding
Resilience
Entrepreneurship
Consistency

Features:

Save favourite quotes.
Share quotes as images.
View previous daily quotes.
Display a short explanation of why a quote was selected.

Use a curated quote and message library initially. Personalisation can be rules-based; an AI integration is optional for a future version.

6.3 Today's Focus

A prominent card showing the daily study plan.

Example:

Today's Mission

Task	Progress
Watch 2 lectures	1/2
Solve 3 problems	1/3
Revise yesterday's topic	Pending

Include:

Overall daily progress.
Estimated remaining time.
Start session button.
Completion indicators.

Daily tasks should be generated from the roadmap automatically.

Users should also be able to customise their targets.

6.4 Daily featured challenge

Display one featured challenge every day.

Challenge selection should prioritise:

Questions from the current DSA pattern.
Random questions from the roadmap.
Timed challenges based on previous performance.

Example:

Today's Challenge

Two Sum
Difficulty: Easy
Topic: Arrays
Target time: 15 minutes

[Start Challenge]

The application should track:

Completion.
Time taken.
Number of attempts.
Whether hints or solutions were used.
6.5 Progress overview

Display:

Overall roadmap completion.
Videos completed.
Problems solved.
Patterns mastered.
Current streak.
Total study time.

Use compact progress cards rather than large charts.

6.6 Achievement radar

Show achievements that are close to being unlocked.

Example:

Almost there!

2 more problems to unlock Problem Solver.
3 more days to unlock Consistency Master.
1 more pattern to unlock Pattern Explorer.

This gives users a reason to return.

6.7 Mystery reward

After completing the daily target, users can unlock a mystery reward.

Possible rewards:

Bonus XP.
Special badges.
Profile titles.
Visual themes.
Destination unlock progress.

Rewards should be cosmetic or progression-based, never affect actual learning performance.

7. DSA Roadmap

The roadmap should follow the structure of the reference tracker:

60-Day Placement Sprint

The reference provides a 60-day placement preparation schedule containing video lectures, LeetCode problems and supporting learning resources.

AlgoQuest should organise the learning experience pattern-wise, preserving the original tracker’s content and sequence wherever possible.

7.1 Roadmap organisation

Suggested structure:

This is an illustrative structure. The actual roadmap should be populated using the reference tracker rather than inventing or replacing its learning sequence.

7.2 Roadmap interface

Each pattern should appear as a card.

Example:

Arrays

8 lectures
15 problems
5 completed lectures
9 solved problems
65% completion

Clicking a pattern opens its detailed learning page.

7.3 Lecture tracking

Each lecture should contain:

Lecture title.
Video URL.
Source/platform.
Estimated duration.
Completion status.
Personal notes.
Date completed.

Statuses:

Not started.
In progress.
Completed.
7.4 Problem tracking

Each problem should contain:

Field	Description
Title	Problem name
Platform	LeetCode / GFG / Other
URL	External problem link
Pattern	Associated DSA pattern
Difficulty	Easy / Medium / Hard
Status	Not started / Attempted / Solved
Attempts	Number of attempts
Time taken	Time spent
Independent solve	Yes / No
Notes	Personal observations
Revision status	Due / Upcoming / Completed

Users should be able to open the problem directly on its original platform.

7.5 Problem completion

A problem should not automatically count as mastered simply because the user clicked a completion button.

Allow the user to distinguish between:

Solved independently.
Solved with hints.
Solved after viewing the solution.
Unable to solve.

This distinction should influence mastery calculations.

8. Gamification System

Gamification should be medium-level RPG progression.

The purpose is to encourage consistent learning without making the application feel childish.

8.1 XP system

Users earn experience points for completing learning activities.

Suggested initial XP values:

Activity	XP
Complete a lecture	15
Complete lecture notes	5
Solve an Easy problem independently	20
Solve a Medium problem independently	35
Solve a Hard problem independently	50
Solve with hints	50% of base XP
Complete a revision	10
Complete daily target	30
Complete a weekly target	100
Complete a pattern	150

XP should be awarded only once for the same completion event.

Revisions and new independent attempts can earn separate, limited XP.

8.2 Levels

Users progress through levels based on accumulated XP.

Example:

Level	Title
1	Beginner
2	Apprentice
3	Problem Solver
4	Algorithm Explorer
5	Code Warrior
6	Pattern Master
7	Interview Ready
8	Algorithm Architect

The XP thresholds should be configurable.

Display:

Current level.
Total XP.
XP required for the next level.
Progress bar.
8.3 Streaks

Track consecutive days of meaningful learning activity.

A day should count when the user completes a minimum qualifying activity, such as:

One lecture, or
One problem, or
One revision.

Do not count simply opening the website.

Features:

Current streak.
Longest streak.
Streak calendar.
Optional streak freeze.

Streak freezes should be limited to avoid making the streak meaningless.

8.4 Daily and weekly quests

Daily quests are generated from the roadmap.

Examples:

Watch two lectures.
Solve three problems.
Complete one revision.
Finish one pattern exercise.

Weekly quests:

Solve 15 problems.
Complete 5 lectures.
Revise 3 previous patterns.

Users can also add optional challenges.

8.5 Boss battles

After completing a DSA pattern, users unlock a Boss Challenge.

Example:

Arrays Boss Battle

3 mixed array problems.
One Easy.
One Medium.
One Hard.

The challenge has a time limit and a completion score.

A successful challenge unlocks:

Boss badge.
Bonus XP.
Pattern completion status.
8.6 Achievements

Suggested badges:

Achievement	Requirement
First Blood	Solve first problem
Getting Started	Complete 5 lectures
Problem Solver	Solve 25 problems
Consistency Master	Maintain a 7-day streak
Dedicated Developer	Maintain a 30-day streak
Pattern Explorer	Complete 5 patterns
Boss Slayer	Complete 5 boss challenges
Century Club	Solve 100 problems
Revision Expert	Complete 50 revisions
8.7 Skill tree

A visual representation of DSA mastery.

Each pattern is represented as a node.

Completing prerequisites unlocks related patterns.

For example:

The tree should represent learning progress, not necessarily enforce a strict prerequisite order.

8.8 Personal records

Track:

Most problems solved in one day.
Longest streak.
Most productive week.
Fastest problem solve.
Most difficult problem solved.
Most improved pattern.
9. Focus Mode

A dedicated distraction-free study interface.

Timer

Use the Pomodoro technique:

25 minutes focused work.
5 minutes break.

Users should be able to start, pause, resume and reset the timer.

Session interface

Display:

Current task.
Timer.
Session progress.
Notes area.
Mark complete button.

After completing a session, record:

Duration.
Associated lecture or problem.
Date.
XP earned.

Users should also be able to log study sessions manually.

The timer should work reliably on both desktop and mobile.

10. Revision System

One of the most important features.

Users often solve a DSA problem once and forget the approach later.

AlgoQuest should automatically schedule revision.

10.1 Spaced repetition

Use an initial revision schedule:

Revision	When
Revision 1	1 day later
Revision 2	3 days later
Revision 3	7 days later
Revision 4	14 days later
Revision 5	30 days later

The schedule should be configurable.

10.2 Revision dashboard

Display three categories:

Due today.
Upcoming.
Overdue.

Each revision card should show:

Problem name.
Pattern.
Difficulty.
Last solved date.
Previous attempts.
10.3 Revision workflow

After revisiting a problem, users can select:

Solved independently.
Needed a hint.
Forgot the approach.
Unable to solve.

Based on the result, the next revision date can be adjusted.

For example:

Independent solve → move to the next interval.
Needed a hint → repeat at a shorter interval.
Unable to solve → reschedule soon and flag for further practice.
10.4 Manual revision

Users should also be able to:

Add any problem to revision.
Reschedule a revision.
Mark a problem for extra practice.
Add personal revision notes.
11. Beyond the Code

This is the personal ambition section.

Its purpose is to connect everyday DSA preparation with the bigger things users want from life.

It should feel like a visual journey, not another statistics page.

The section will contain four components.

11.1 The World Map

A visual collection of destinations users want to visit.

4
4 images

Each destination appears as a card.

Example:

New York

Status: Locked

Unlock milestone: Solve 100 DSA problems.

London

Status: Locked

Unlock milestone: Complete 10 DSA patterns.

Tokyo

Status: Locked

Unlock milestone: Maintain a 30-day learning streak.

San Francisco

Status: Locked

Unlock milestone: Complete the entire DSA roadmap.

Users should be able to:

Add custom destinations.
Upload destination images.
Set custom unlock milestones.
Add personal notes.
Mark destinations as visited.

Important: Unlocking a destination is symbolic. It represents progress towards an ambition, not an actual travel achievement.

11.2 Career Quest

A collection of professional milestones.

Suggested cards:

First internship.
First software engineering job.
First international opportunity.
First $1,000 earned through tech.
First open-source contribution.
First startup launched.
First 10,000 users for a product.

Each milestone has three states:

Locked → In Progress → Achieved.

Career milestones should be marked complete manually or through verified evidence where appropriate.

They should not unlock automatically just because a user earns XP.

11.3 Vision Board

A customisable collection of personal goals.

Categories:

Career.
Financial freedom.
Travel.
Experiences.
Personal growth.
Entrepreneurship.

Each card can contain:

Image.
Title.
Description.
Target date.
Progress.
Personal notes.

Example:

Build a successful SaaS product

Target: Launch a product with paying customers.

11.4 Proof Wall

A collection of actual accomplishments.

Examples:

Projects shipped.
Hackathons won.
Certifications earned.
Problems solved.
Internships completed.
Offers received.
Open-source contributions.

Users can add:

Achievement title.
Description.
Date.
Image or screenshot.
External URL.

This creates a record of real progress rather than just aspirations.

11.5 A Message From Your Future Self

An occasional personalised message written from the perspective of the person the user wants to become.

Example:

Remember when you were struggling with recursion? You eventually figured it out. Keep going.

Features:

Daily or occasional messages.
Custom future-self letter.
Scheduled letter unlock after 30, 60 or 90 days.
Personal goals as context.

This feature should be thoughtful rather than excessively frequent.

12. Daily Motivation Engine

The daily motivation system should combine quotes, personal messages and learning context.

Inputs

The system can consider:

Current streak.
Recent study activity.
Problems solved.
Current DSA pattern.
Missed daily targets.
Upcoming milestones.
User's selected ambitions.
Output

One personalised motivational card per day.

Example logic:

User behaviour	Message category
Missed study yesterday	Comeback
Maintaining streak	Consistency
Struggling with problems	Patience
Completing patterns	Progress
Approaching a milestone	Ambition
Inactive for several days	Restarting

The system should avoid guilt-based messages.

Users should be able to:

Save messages.
Share messages.
View previous messages.
Select preferred categories.
Disable motivational messages.
13. Analytics

The analytics section should help users understand their actual learning progress.

Learning analytics
Total lectures completed.
Total problems solved.
Problems by difficulty.
Problems by pattern.
Total study hours.
Weekly activity.
Monthly activity.
Performance analytics
Independent solve percentage.
Hint usage.
Average time per problem.
Repeated attempts.
Revision success rate.
Pattern mastery.
Consistency analytics
Current streak.
Longest streak.
Active days.
Weekly completion rate.
Missed daily targets.
Pattern mastery

Each pattern should have a mastery score.

The score should consider:

Number of problems solved.
Independent solving.
Difficulty distribution.
Revision performance.
Boss challenge completion.

Completion and mastery must remain separate.

Watching every lecture does not necessarily mean mastering a pattern.

14. User Authentication and Synchronisation

The application should support accounts from the beginning.

Authentication

Support:

Google sign-in.
Email/password.
Email verification.
Password reset.
Cloud synchronisation

Users should be able to access the same progress from:

Laptop.
Desktop.
Mobile browser.

All progress should be associated with the authenticated user.

The application should handle:

Session persistence.
Data loading states.
Network failures.
Sync errors.
Concurrent updates.
Future expansion

The architecture should support:

Public user profiles.
Shareable progress pages.
Multiple roadmaps.
Community challenges.
Leaderboards.

These should not be built in V1.

15. Recommended Technical Stack

The stack should be simple enough to build and maintain as a solo project.

Layer	Technology	Reason
Frontend	Next.js	Full-stack React framework
Language	TypeScript	Type safety
Styling	Tailwind CSS	Fast UI development
Components	shadcn/ui	Consistent interface
Icons	Lucide	Clean icon system
Backend	Supabase	Backend and authentication
Database	PostgreSQL	Structured progress data
Authentication	Supabase Auth	Login and account management
Storage	Supabase Storage	Profile and vision board images
Charts	Recharts	Analytics
Animations	Framer Motion	Subtle transitions
Hosting	Vercel	Deployment
PWA	Next.js PWA support	Mobile-friendly installation
Why this stack?

You need authentication, cloud synchronisation, relational data and image storage.

Supabase provides these without requiring you to build a separate backend infrastructure.

Next.js and TypeScript provide a good foundation for expanding the application later.

16. Database Architecture

The database should be designed around users, roadmaps and learning progress.

Suggested tables:

Table	Purpose
users / profiles	User information and preferences
roadmaps	Learning roadmap metadata
patterns	DSA patterns
lectures	Video lecture information
problems	DSA problem information
user_lecture_progress	Lecture completion
user_problem_progress	Problem attempts and status
revision_schedule	Scheduled revisions
study_sessions	Focus sessions
daily_tasks	Daily quests
xp_transactions	XP history
achievements	Available achievements
user_achievements	Unlocked achievements
user_streaks	Streak information
user_preferences	Settings and targets
daily_quotes	Quote library
saved_quotes	Favourite quotes
destinations	World Map cards
user_destinations	Destination progress
career_milestones	Career milestone definitions
user_milestones	User milestone progress
vision_board	Personal ambition cards
proof_wall	Actual accomplishments
Important database rules
Every user's progress must be associated with their user ID.
Use Supabase Row Level Security.
Users should only access their own private progress.
Roadmap definitions should be separate from user progress.
XP should be stored as transactions rather than just one editable number.
Store timestamps in UTC and display them in the user's local timezone.
Avoid storing calculated statistics redundantly unless performance requires it.
17. Core User Journey

The ideal daily workflow:

The experience should make it easy to resume unfinished work.

Users should not need to navigate through multiple pages just to complete their daily tasks.

18. Main Functional Requirements
ID	Requirement	Priority
FR-01	User registration and login	P0
FR-02	Cloud progress synchronisation	P0
FR-03	Dashboard with daily progress	P0
FR-04	Pattern-based roadmap	P0
FR-05	Lecture tracking	P0
FR-06	Problem tracking	P0
FR-07	External video and problem links	P0
FR-08	Daily task generation	P0
FR-09	XP and level system	P0
FR-10	Streak tracking	P0
FR-11	Daily motivational messages	P0
FR-12	Pomodoro timer	P0
FR-13	Automatic revision scheduling	P0
FR-14	Manual revision management	P0
FR-15	Achievements and badges	P1
FR-16	Daily featured challenge	P1
FR-17	Boss battles	P1
FR-18	Skill tree	P1
FR-19	Beyond the Code	P1
FR-20	Analytics dashboard	P1
FR-21	Mystery rewards	P1
FR-22	Shareable progress	P2
FR-23	Community challenges	P2
FR-24	AI-powered motivation	P2

P0 = Essential for the first usable release.
P1 = Important after the core experience works.
P2 = Future expansion.

19. Development Roadmap

Build the product in stages. Avoid attempting every feature simultaneously.

Phase 1 — Core Application

Goal: A fully functional DSA tracker.

Build:

Next.js project setup.
Supabase integration.
Authentication.
Database schema.
Dashboard layout.
Roadmap interface.
Pattern pages.
Lecture tracking.
Problem tracking.
Cloud synchronisation.

Deliverable: Users can log in, follow the roadmap and track learning progress.

Phase 2 — Gamification

Build:

XP system.
Levels.
Streaks.
Daily quests.
Achievements.
Progress animations.
Daily featured challenge.

Deliverable: Learning progress becomes rewarding and visible.

Phase 3 — Revision and Focus

Build:

Pomodoro timer.
Study sessions.
Automatic revision scheduling.
Manual revision.
Revision dashboard.
Revision performance tracking.

Deliverable: A complete daily DSA preparation workflow.

Phase 4 — Beyond the Code

Build:

World Map.
Destination cards.
Career Quest.
Vision Board.
Proof Wall.
Future-self messages.

Deliverable: Users can connect learning progress with long-term ambitions.

Phase 5 — Analytics and Polish

Build:

Learning analytics.
Pattern mastery.
Weekly reports.
Mobile optimisation.
PWA support.
Performance improvements.
Error handling.

Deliverable: A polished, reliable product ready for regular use.

20. UI/UX Requirements

The product should have a consistent layout across all screens.

Desktop

Suggested layout:

Mobile

Use:

Responsive cards.
Compact dashboard.
Bottom navigation.
Collapsible sections.
Touch-friendly controls.
Full-screen focus timer.

The mobile experience should not simply be a compressed desktop interface.

21. Product Success Metrics

For personal use, the most important metric is consistent learning.

Track:

Metric	What it measures
Daily active study days	Consistency
Problems solved per week	Practice volume
Lectures completed	Learning progress
Revision completion rate	Retention effort
Independent solve percentage	Problem-solving ability
Average daily study time	Time investment
Weekly roadmap completion	Schedule adherence
7-day and 30-day activity	Long-term engagement

Avoid treating website visits or XP as the main measure of success.

The real objective is improving DSA ability and becoming interview-ready.

22. Important Product Rules

These rules should guide implementation.

1. Learning comes before gamification.
Rewards should encourage actual study, not meaningless clicking.

2. Completion is different from mastery.
Watching a lecture or marking a problem complete should not automatically imply understanding.

3. No punishment for missing days.
Streaks can reset, but users should never lose previously earned XP or achievements.

4. Daily motivation should be personalised.
Avoid displaying the same generic quotes to everyone.

5. The dashboard should change meaningfully.
Show changing challenges, milestones, revisions and progress rather than random content on every refresh.

6. Users should control their goals.
The roadmap should provide structure without becoming restrictive.

7. Beyond the Code should remain personal.
Users should be able to add their own ambitions rather than being restricted to predefined destinations.

23. Final Product Vision

AlgoQuest should eventually become a personal development companion for aspiring software engineers.

It starts with DSA preparation, but the bigger idea is to help users stay consistent while working towards a career and life they want.

The product should make three things clear every time someone opens it:

Today's work: What do I need to accomplish?
My progress: How far have I come?
My ambition: What am I working towards?

The most important design principle is:

Your daily tasks should move you forward. Your progress should keep you motivated. Your ambitions should remind you why you started.

My implementation recommendation

Do not build all 23+ features in the first development cycle.

Start with:

Authentication and cloud sync.
Dashboard.
Pattern-based 60-day roadmap.
Lecture and problem tracking.
XP, levels and streaks.
Daily personalised motivation.
Pomodoro timer.
Revision scheduling.

Once these work reliably, add Beyond the Code, boss battles, mystery rewards and analytics.

The first milestone is simple: Open the website, immediately know what to study, complete the work, see meaningful progress and want to return tomorrow.

If you want, I can:

Define the MVP schema
Plan Phase 1 implementation
Design the daily task engine
