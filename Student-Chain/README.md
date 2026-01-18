# Educational Credentials Blockchain Platform Contract

A comprehensive decentralized system for managing academic courses, tracking learner progress, issuing blockchain-verified certificates, and maintaining immutable educational achievement records on the Stacks blockchain.

## Overview

This smart contract provides a complete educational platform infrastructure that enables instructors to create courses, students to enroll and track progress, and administrators to issue verifiable credentials. All data is stored immutably on the blockchain, ensuring transparent and tamper-proof academic records.

## Features

### Course Management
- Create and update educational courses with detailed metadata
- Set prerequisites, difficulty levels, and enrollment capacity
- Track enrolled student count and course status
- Instructor-controlled course activation/deactivation

### Student Enrollment
- Enroll in courses with prerequisite validation
- Pay enrollment fees (configurable by contract owner)
- Track progress percentage throughout course completion
- Automatic status updates based on progress

### Achievement System
- Define custom achievement types with point values
- Award achievements to students with performance scores
- Track student experience points and automatic level progression
- Comprehensive achievement verification system

### Certificate Issuance
- Issue blockchain-verified digital certificates
- Generate unique verification hashes for each certificate
- Record final scores and grades
- Certificate revocation capability for administrators

### Student Profiles
- Track total credits earned
- Monitor achievement count and experience points
- Automatic level calculation based on performance
- Reputation and activity tracking

### Instructor Profiles
- Track courses created and students taught
- Store average ratings and specializations
- Verified instructor status system

### Course Reviews
- Submit ratings (1-5 scale) for completed courses
- Optional text feedback
- Timestamped review records

## Constants

### Error Codes
- `ERR-UNAUTHORIZED-ACCESS (u1000)` - User lacks required permissions
- `ERR-RESOURCE-NOT-FOUND (u1001)` - Requested resource does not exist
- `ERR-DUPLICATE-ENTRY-EXISTS (u1002)` - Entry already exists in system
- `ERR-INVALID-INPUT-DATA (u1003)` - Provided input does not meet validation requirements
- `ERR-INSUFFICIENT-BALANCE (u1004)` - User lacks required STX balance
- `ERR-COURSE-INACTIVE (u1005)` - Course is not currently active
- `ERR-PREREQUISITES-NOT-MET (u1006)` - Required prerequisite courses not completed
- `ERR-ACHIEVEMENT-DISABLED (u1007)` - Achievement type is not active
- `ERR-SCORE-OUT-OF-RANGE (u1008)` - Score value exceeds valid range
- `ERR-ENROLLMENT-CAPACITY-REACHED (u1009)` - Course has reached maximum enrollment

### System Configuration
- `max-title-length: u100` - Maximum characters for titles
- `max-description-length: u500` - Maximum characters for descriptions
- `passing-grade-threshold: u60` - Minimum score required for certificate
- `max-score-value: u100` - Maximum possible score
- `enrollment-fee-amount: u1000000` - Default enrollment fee (configurable)

## Public Functions

### Course Management

#### create-course
Creates a new course in the platform.

**Parameters:**
- `title` (string-ascii 100) - Course title
- `description` (string-ascii 500) - Course description
- `credits` (uint) - Number of credits awarded
- `difficulty` (string-ascii 20) - Difficulty level
- `prereqs` (list 10 uint) - List of prerequisite course IDs
- `capacity` (uint) - Maximum number of students

**Returns:** Course ID (uint)

**Requirements:**
- System must be operational
- Valid title, description, and difficulty
- Credits and capacity must be greater than 0
- Prerequisite list must not exceed 10 items

#### update-course
Updates an existing course's information.

**Parameters:**
- `course-id` (uint) - ID of course to update
- `new-title` (string-ascii 100) - Updated title
- `new-description` (string-ascii 500) - Updated description
- `active-status` (bool) - Whether course is active

**Returns:** Boolean success

**Requirements:**
- Caller must be course instructor
- Valid course ID, title, and description

### Student Enrollment

#### enroll-in-course
Enrolls the caller in a specified course.

**Parameters:**
- `course-id` (uint) - ID of course to enroll in

**Returns:** Boolean success

**Requirements:**
- System must be operational
- Course must be active
- Enrollment capacity not reached
- Sufficient STX balance for enrollment fee
- No existing enrollment
- All prerequisites completed

**Effects:**
- Transfers enrollment fee to contract owner
- Creates enrollment record
- Increments course enrolled count
- Updates student profile

#### update-progress
Updates a student's progress in a course (instructor only).

**Parameters:**
- `student` (principal) - Student's address
- `course-id` (uint) - Course ID
- `progress` (uint) - Progress percentage (0-100)

**Returns:** Boolean success

**Requirements:**
- Caller must be course instructor
- Valid student address, course ID, and progress value
- Enrollment must exist

**Effects:**
- Updates progress percentage
- Automatically sets status to "completed" when progress reaches 100%

### Achievement System

#### create-achievement
Creates a new achievement type (owner only).

**Parameters:**
- `title` (string-ascii 100) - Achievement title
- `description` (string-ascii 500) - Achievement description
- `category` (string-ascii 50) - Achievement category
- `points` (uint) - Experience points awarded
- `requirements` (string-ascii 300) - Requirements description

**Returns:** Achievement ID (uint)

**Requirements:**
- Caller must be contract owner
- All text inputs must meet length requirements
- Points must be greater than 0

#### award-achievement
Awards an achievement to a student.

**Parameters:**
- `student` (principal) - Student's address
- `achievement-id` (uint) - Achievement ID to award
- `score` (uint) - Performance score (0-100)
- `notes` (optional string-ascii 200) - Optional notes

**Returns:** Boolean success

**Requirements:**
- Caller must be contract owner or achievement creator
- Achievement must be active
- Valid score range (0-100)
- Student has not already earned this achievement

**Effects:**
- Records achievement with timestamp and verifier
- Updates student's experience points and achievement count
- Recalculates student level

### Certificate Management

#### issue-certificate
Issues a digital certificate for course completion.

**Parameters:**
- `student` (principal) - Student's address
- `course-id` (uint) - Course ID
- `score` (uint) - Final score (must be 60 or higher)
- `grade` (string-ascii 10) - Letter grade

**Returns:** Certificate ID (uint)

**Requirements:**
- Caller must be course instructor
- Valid student enrollment exists
- Score meets passing threshold (60+)
- Valid grade string

**Effects:**
- Creates certificate with unique verification hash
- Updates enrollment status to "completed"
- Records final score and completion timestamp
- Updates student's total credits

#### revoke-certificate
Revokes a previously issued certificate.

**Parameters:**
- `certificate-id` (uint) - Certificate ID to revoke

**Returns:** Boolean success

**Requirements:**
- Caller must be contract owner or certificate issuer
- Certificate must exist and not already be revoked

### Reviews and Ratings

#### submit-review
Submits a review for a completed course.

**Parameters:**
- `course-id` (uint) - Course ID
- `rating` (uint) - Rating value (1-5)
- `feedback` (optional string-ascii 300) - Optional feedback text

**Returns:** Boolean success

**Requirements:**
- System must be operational
- Valid rating (1-5)
- Course must be completed by caller

### Administrative Functions

#### enable-maintenance
Enables maintenance mode, pausing platform operations (owner only).

**Returns:** Boolean success

#### disable-maintenance
Disables maintenance mode, resuming platform operations (owner only).

**Returns:** Boolean success

#### set-enrollment-fee
Updates the enrollment fee amount (owner only).

**Parameters:**
- `new-fee` (uint) - New fee amount in microSTX

**Returns:** Boolean success

#### verify-instructor
Marks an instructor as verified (owner only).

**Parameters:**
- `instructor` (principal) - Instructor's address

**Returns:** Boolean success

## Read-Only Functions

### get-course
Retrieves detailed information about a specific course.

**Parameters:** `course-id` (uint)

**Returns:** Course data or none

### get-enrollment
Retrieves enrollment details for a student in a course.

**Parameters:** `student` (principal), `course-id` (uint)

**Returns:** Enrollment data or none

### get-achievement
Retrieves achievement definition details.

**Parameters:** `achievement-id` (uint)

**Returns:** Achievement data or none

### get-student-achievement
Retrieves a student's earned achievement record.

**Parameters:** `student` (principal), `achievement-id` (uint)

**Returns:** Student achievement data or none

### get-certificate
Retrieves certificate information by ID.

**Parameters:** `certificate-id` (uint)

**Returns:** Certificate data or none

### get-student-profile
Retrieves complete student profile data.

**Parameters:** `student` (principal)

**Returns:** Student profile or none

### get-instructor-profile
Retrieves complete instructor profile data.

**Parameters:** `instructor` (principal)

**Returns:** Instructor profile or none

### get-review
Retrieves a student's review for a specific course.

**Parameters:** `student` (principal), `course-id` (uint)

**Returns:** Review data or none

### get-platform-stats
Retrieves platform-wide statistics and configuration.

**Returns:** Object containing:
- Contract owner address
- Maintenance mode status
- Current enrollment fee
- Total courses, achievements, and certificates issued

### verify-certificate
Verifies the authenticity and validity of a certificate.

**Parameters:** `certificate-id` (uint)

**Returns:** Verification data including validity status, recipient, course, score, issuance timestamp, and verification hash

## Data Structures

### Course
- title, description, instructor
- credits, difficulty level
- prerequisites (list of course IDs)
- max students, enrolled count
- active status, creation/update timestamps

### Enrollment
- enrolled timestamp, progress percentage
- status (enrolled, in-progress, completed)
- optional final score and completion timestamp

### Achievement Definition
- title, description, category
- points, requirements description
- active status, creator, creation timestamp

### Student Achievement
- earned timestamp, verified by
- score, optional notes

### Digital Certificate
- recipient, course ID, optional achievement ID
- issuer, issuance timestamp
- grade, score, verification hash
- revocation status

### Student Profile
- total credits, achievement count
- experience points, calculated level
- join date, last active timestamp, reputation

### Instructor Profile
- courses created, students taught
- average rating, join date
- verification status, specializations

### Course Review
- rating (1-5), optional feedback
- submission timestamp

## Level Progression

Student levels are automatically calculated based on experience points:
- Level 1: 0-499 points
- Level 2: 500-1,999 points
- Level 3: 2,000-4,999 points
- Level 4: 5,000-9,999 points
- Level 5: 10,000+ points

## Usage Examples

### Creating a Course
```clarity
(contract-call? .education-platform create-course
  "Introduction to Blockchain"
  "Learn the fundamentals of blockchain technology"
  u3
  "Beginner"
  (list)
  u50
)
```

### Enrolling in a Course
```clarity
(contract-call? .education-platform enroll-in-course u1)
```

### Issuing a Certificate
```clarity
(contract-call? .education-platform issue-certificate
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1
  u85
  "B+"
)
```

### Awarding an Achievement
```clarity
(contract-call? .education-platform award-achievement
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1
  u95
  (some "Excellent performance in final project")
)
```