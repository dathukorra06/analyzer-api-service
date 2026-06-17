-- =====================================================================================
-- GitHub Profile Analyzer API - MySQL Database Schema & Data Dictionary
-- =====================================================================================

-- -----------------------------------------------------------------------------------
-- DATABASE CREATION
-- -----------------------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS `github_analyzer`
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE `github_analyzer`;

-- -----------------------------------------------------------------------------------
-- DATA DICTIONARY
-- -----------------------------------------------------------------------------------
-- TABLE: profiles
-- Stores the core immutable metadata of a GitHub user retrieved from the GitHub API.
-- Columns:
--   - id: Auto-incrementing primary key.
--   - github_id: The unique numeric ID assigned by GitHub to the user.
--   - github_username: The user's GitHub handle (e.g., 'torvalds'). Indexed as requested.
--   - display_name: The user's public profile name.
--   - bio: The user's public biography text.
--   - location: The user's specified location.
--   - company: The user's specified company.
--   - blog: URL to the user's blog or website.
--   - profile_url: Direct URL to the GitHub profile page.
--   - avatar_url: Direct URL to the user's avatar image.
--   - account_creation_date: Timestamp of when the GitHub account was created.
--   - last_analyzed_at: Timestamp of when this application last analyzed the profile.
--   - created_at: Timestamp of record insertion.
--   - updated_at: Timestamp of last record update.
--
-- TABLE: profile_insights
-- Stores the computed analytical data and metrics derived from the user's repositories.
-- Columns:
--   - id: Auto-incrementing primary key.
--   - github_id: Foreign key referencing profiles.github_id.
--   - public_repository_count: Total number of public repositories.
--   - follower_count: Total number of followers. Indexed for fast range filtering.
--   - following_count: Total number of accounts the user is following.
--   - total_stars_earned: Sum of all stars across all public repositories. Indexed.
--   - total_forks_received: Sum of all forks across all public repositories.
--   - top_programming_language: Most frequently used primary language across repos. Indexed.
--   - average_repository_age_days: Average age of repositories in days since last push.
--   - most_active_commit_year: The year the user pushed to the most repositories.
--   - language_distribution: JSON map of languages and their frequencies.
--   - topic_distribution: JSON map of repository topics and their frequencies.
--   - has_readme_count: Number of repositories that likely contain a README.
--   - fork_ratio: Ratio of forked repositories to original repositories.
--   - most_starred_repo: JSON object containing {name, stars, url} of the most starred repo.
--   - most_forked_repo: JSON object containing {name, forks, url} of the most forked repo.
--   - open_source_license_count: Number of repositories using recognized open-source licenses.
--   - created_at: Timestamp of record insertion.
--   - updated_at: Timestamp of last record update.

-- -----------------------------------------------------------------------------------
-- TABLE STRUCTURES
-- -----------------------------------------------------------------------------------

-- Create the profiles table
CREATE TABLE IF NOT EXISTS `profiles` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `github_id` BIGINT NOT NULL COMMENT 'GitHub user numeric ID — immutable identifier',
  `github_username` VARCHAR(39) NOT NULL,
  `display_name` VARCHAR(255) DEFAULT NULL,
  `bio` TEXT DEFAULT NULL,
  `location` VARCHAR(255) DEFAULT NULL,
  `company` VARCHAR(255) DEFAULT NULL,
  `blog` VARCHAR(500) DEFAULT NULL,
  `profile_url` VARCHAR(500) NOT NULL,
  `avatar_url` VARCHAR(500) DEFAULT NULL,
  `account_creation_date` DATETIME DEFAULT NULL,
  `last_analyzed_at` DATETIME DEFAULT NULL,
  `created_at` DATETIME NOT NULL,
  `updated_at` DATETIME NOT NULL,
  CONSTRAINT `uc_profiles_github_id` UNIQUE (`github_id`),
  CONSTRAINT `uc_profiles_github_username` UNIQUE (`github_username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create indexes on profiles
CREATE INDEX `idx_profiles_last_analyzed_at` ON `profiles` (`last_analyzed_at`);
CREATE INDEX `idx_profiles_account_creation_date` ON `profiles` (`account_creation_date`);

-- Create the profile_insights table
CREATE TABLE IF NOT EXISTS `profile_insights` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `github_id` BIGINT NOT NULL,
  `public_repository_count` INT NOT NULL DEFAULT 0,
  `follower_count` INT NOT NULL DEFAULT 0 COMMENT 'Indexed for range filtering',
  `following_count` INT NOT NULL DEFAULT 0,
  `total_stars_earned` INT NOT NULL DEFAULT 0,
  `total_forks_received` INT NOT NULL DEFAULT 0,
  `top_programming_language` VARCHAR(100) DEFAULT NULL COMMENT 'Indexed for language filtering',
  `average_repository_age_days` FLOAT DEFAULT NULL,
  `most_active_commit_year` SMALLINT DEFAULT NULL,
  `language_distribution` JSON DEFAULT NULL COMMENT '{ "JavaScript": 12, "Python": 5 }',
  `topic_distribution` JSON DEFAULT NULL COMMENT '{ "machine-learning": 3, "web": 7 }',
  `has_readme_count` INT NOT NULL DEFAULT 0 COMMENT 'Number of repos with a README',
  `fork_ratio` FLOAT DEFAULT NULL COMMENT 'Ratio of forks to total repos (0-1)',
  `most_starred_repo` JSON DEFAULT NULL COMMENT '{ name, stars, url } of the most starred repository',
  `most_forked_repo` JSON DEFAULT NULL COMMENT '{ name, forks, url } of the most forked repository',
  `open_source_license_count` INT NOT NULL DEFAULT 0 COMMENT 'Number of repos with a recognized open-source license',
  `created_at` DATETIME NOT NULL,
  `updated_at` DATETIME NOT NULL,
  CONSTRAINT `uc_profile_insights_github_id` UNIQUE (`github_id`),
  CONSTRAINT `fk_profile_insights_github_id` FOREIGN KEY (`github_id`) REFERENCES `profiles` (`github_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create indexes on profile_insights
CREATE INDEX `idx_profile_insights_follower_count` ON `profile_insights` (`follower_count`);
CREATE INDEX `idx_profile_insights_top_programming_language` ON `profile_insights` (`top_programming_language`);
CREATE INDEX `idx_profile_insights_total_stars_earned` ON `profile_insights` (`total_stars_earned`);
