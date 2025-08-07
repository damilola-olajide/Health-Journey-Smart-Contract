# Health Journey Smart Contract

A blockchain-based fitness tracking system built on Stacks that helps users create workout routines, track their progress, and earn NFT medals for achieving fitness milestones.

## Overview

The Health Journey Smart Contract allows users to:
- Create personalized workout routines with detailed exercise instructions
- Track completion of workout sessions
- Earn progressive NFT medals based on fitness achievements
- Monitor their overall fitness journey and statistics

## Features

### 🏋️ Workout Management
- **Create Routines**: Set up custom workout routines with names and detailed exercise descriptions
- **Complete Routines**: Mark workout sessions as completed to track progress
- **Modify Routines**: Update routine details before completion
- **Cancel Routines**: Remove routines that are no longer needed

### 🏆 Achievement System
Users earn NFT medals for reaching fitness milestones:
- **First Workout**: Complete your first routine
- **Dedicated-10**: Complete 10 workout routines
- **Champion-50**: Complete 50 workout routines  
- **Fitness Legend**: Complete 100 workout routines

### 📊 Progress Tracking
- Total routines created
- Completed routines count
- Active (ongoing) routines count
- Individual routine status and completion dates

## Core Functions

### Public Functions

#### `create-routine`
```clarity
(create-routine (routine-name (string-utf8 256)) (exercise-details (string-utf8 1024)))
```
Creates a new workout routine with a name and exercise details.

#### `complete-routine`
```clarity
(complete-routine (routine-id uint))
```
Marks a workout routine as completed and evaluates milestone achievements.

#### `cancel-routine`
```clarity
(cancel-routine (routine-id uint))
```
Removes a workout routine from the system.

#### `modify-routine`
```clarity
(modify-routine (routine-id uint) (routine-name (string-utf8 256)) (exercise-details (string-utf8 1024)))
```
Updates the name and exercise details of an uncompleted routine.

### Read-Only Functions

#### `check-routine`
```clarity
(check-routine (routine-id uint) (member principal))
```
Retrieves detailed information about a specific workout routine.

#### `view-progress`
```clarity
(view-progress (member principal))
```
Returns comprehensive progress statistics for a member.

#### `has-fitness-medal`
```clarity
(has-fitness-medal (member principal) (medal-name (string-ascii 50)))
```
Checks if a member has earned a specific fitness medal.

#### `routine-exists`
```clarity
(routine-exists (routine-id uint) (member principal))
```
Verifies if a workout routine exists for a given member.

## Data Structure

### Workout Routines
```clarity
{
    routine-name: (string-utf8 256),
    exercise-details: (string-utf8 1024),
    completed: bool,
    created-on: uint,
    completed-on: (optional uint)
}
```

### Member Progress
```clarity
{
    total-routines: uint,
    completed-routines: uint,
    active-routines: uint
}
```

### Fitness Accomplishments
```clarity
{
    earned: bool,
    earned-on: uint
}
```

## Error Codes

- `u100`: Not authorized (not trainer)
- `u101`: Workout routine not found
- `u102`: Routine already completed
- `u103`: Not a member
- `u104`: Invalid routine (empty name or exceeds length limits)

## Usage Example

1. **Create a routine**: Call `create-routine` with your workout name and exercise details
2. **Complete workouts**: Use `complete-routine` when you finish a workout session
3. **Track progress**: Check your stats with `view-progress`
4. **Earn medals**: Automatically receive NFT medals as you hit milestones
5. **Modify routines**: Update routine details using `modify-routine` before completion

## NFT Collection

The contract mints unique NFT medals (`fitness-medal`) that serve as permanent proof of fitness achievements on the blockchain. These medals are tied to specific milestone accomplishments and can be viewed, traded, or showcased like any other NFT.

## Contract Deployment

Deploy this contract on Stacks blockchain. The deploying address becomes the `fitness-trainer` with administrative privileges.

---

*Built with Clarity smart contract language for the Stacks blockchain ecosystem.*