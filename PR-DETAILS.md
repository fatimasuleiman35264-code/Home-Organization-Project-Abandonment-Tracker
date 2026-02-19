## Overview

This PR introduces two smart contracts that track home organization project patterns on the Stacks blockchain. The system provides transparent, immutable tracking of organizational purchases and activities to measure the gap between intention and reality.

## Contracts Implemented

### Container Store Regret Coefficient

A comprehensive tracking system for organizational product purchases that calculates money spent on unused items.

**Key Features:**
- Purchase registration with item details, costs, and intended use
- Usage tracking with timestamped logs
- Regret score calculation based on unused item percentages
- Wasted money computation for individual users
- User spending statistics aggregation
- Global purchase and spending analytics

**Core Functions:**
- `register-purchase`: Records new organizational product purchases
- `log-usage`: Tracks actual usage of purchased items
- `deactivate-purchase`: Marks items as inactive (donated/discarded)
- `calculate-regret-score`: Computes percentage of unused items
- `calculate-wasted-money`: Calculates total spending on unused items
- `get-user-stats`: Retrieves comprehensive user statistics

### Pile Relocation vs. Actual Organizing

Distinguishes genuine organizing from merely moving items around by tracking project activities.

**Key Features:**
- Project creation with defined goals, target areas, and deadlines
- Action categorization (organize, discard, relocate, shuffle)
- Effectiveness scoring with weighted action values
- Progress tracking and completion status
- Shuffle ratio calculation to identify non-productive activities
- Deadline monitoring for overdue projects

**Core Functions:**
- `create-project`: Establishes new organization projects
- `log-action`: Records organizing activities with type classification
- `complete-project`: Marks projects as successfully completed
- `calculate-project-effectiveness`: Computes weighted effectiveness scores
- `calculate-shuffle-ratio`: Identifies percentage of unproductive actions
- `calculate-real-organizing-percentage`: Measures actual progress vs. busy work

## Implementation Details

**Data Structures:**
- Maps for purchases, projects, actions, and user statistics
- Efficient indexing for user-to-item relationships
- Separate tracking for usage logs and project actions

**Constants:**
- Error codes for different failure scenarios
- Action type identifiers for categorization
- Effectiveness weights for scoring algorithms
- Usage thresholds for item classification

**Validation:**
- Authorization checks for all state-changing operations
- Input validation for costs, deadlines, and action types
- Active status verification before updates

## Technical Specifications

- **Language**: Clarity
- **Total Lines**: 269 (container-store-regret-coefficient) + 364 (pile-relocation-vs-actual-organizing) = 633 lines
- **Contract Dependencies**: None (standalone contracts)
- **Cross-Contract Calls**: None
- **Traits Used**: None

## Testing Status

- ✅ Syntax validation passed with `clarinet check`
- ✅ No compilation errors
- ⚠️ 14 warnings for potentially unchecked data (acceptable for this implementation)

## Design Decisions

1. **No Cross-Contract Dependencies**: Each contract operates independently for simplicity and reduced gas costs
2. **Principal-Based Ownership**: Uses tx-sender for authorization to ensure only owners can modify their data
3. **Weighted Scoring**: Action effectiveness uses weighted values to differentiate productive from non-productive activities
4. **Block-Based Timestamps**: Uses Stacks block height for immutable, consensus-based time tracking
5. **Fold Operations**: Implements helper functions for calculating aggregated statistics

## Usage Examples

### Recording Organizational Purchases
```clarity
(contract-call? .container-store-regret-coefficient register-purchase 
  "Acrylic Drawer Organizers - Set of 6" 
  u2999 
  "Organize bathroom drawer")
```

### Creating Organization Project
```clarity
(contract-call? .pile-relocation-vs-actual-organizing create-project
  "Kitchen Cabinet Overhaul"
  "Kitchen"
  "Organize all cabinets with proper storage solutions"
  u1440)
```

### Tracking Actions
```clarity
(contract-call? .pile-relocation-vs-actual-organizing log-action
  u1
  u1
  "Sorted spices by category and labeled containers")
```

## Benefits

- **Transparency**: Immutable blockchain records prevent self-deception about organizational habits
- **Accountability**: Public tracking encourages follow-through on projects
- **Financial Awareness**: Clear visibility into spending on organizational products
- **Behavioral Insights**: Data-driven understanding of organizational patterns
- **Reality Check**: Distinguishes actual progress from busy work

## Future Enhancements

- Social comparison features for community accountability
- Recommendation system based on historical success patterns
- Integration with e-commerce platforms for purchase tracking
- Visualization dashboard for analytics
- Notification system for project deadlines

---

**Co-Authored-By**: Warp <agent@warp.dev>
