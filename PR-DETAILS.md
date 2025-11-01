## Overview

This PR introduces two core smart contracts that enable automated meeting declination with data-backed justifications and timezone-based scheduling conflicts.

## Contracts Added

### 1. Justification Jukebox (`justification-jukebox.clar`)

A smart contract that manages a catalog of meeting declination justifications aligned to organizational OKRs with built-in credibility tracking.

**Key Features:**
- **Justification Registry**: Store and manage pre-approved excuse templates
- **Credibility Scoring**: 1-100 scale for justification believability
- **OKR Alignment**: Map justifications to organizational objectives
- **Usage Tracking**: Monitor justification frequency to avoid overuse
- **User Preferences**: Customize minimum credibility thresholds and preferred categories
- **Recommendation Engine**: Calculate adjusted scores based on historical usage

**Public Functions:**
- `register-justification` - Add new justification templates (owner only)
- `use-justification` - Select and record justification usage
- `set-user-preferences` - Configure personal preferences
- `deactivate-justification` / `reactivate-justification` - Manage justification lifecycle

**Read-Only Functions:**
- `get-justification` - Retrieve justification details
- `get-user-history` - Check personal usage patterns
- `get-category-stats` - View OKR category metrics
- `calculate-recommendation-score` - Compute adjusted credibility

### 2. Timezone Tango (`timezone-tango.clar`)

A smart contract that generates scientifically plausible timezone-based scheduling conflicts with DST support.

**Key Features:**
- **Timezone Registry**: Maintain database of timezones with UTC offsets
- **Conflict Generation**: Create believable scheduling confusion scenarios
- **DST Tracking**: Record daylight saving time transitions
- **Availability Windows**: Define user-specific working hours by timezone
- **Time Difference Calculator**: Compute offset differences between zones
- **Plausibility Scoring**: Rate conflicts based on time difference magnitude

**Public Functions:**
- `register-timezone` - Add timezone with DST parameters (owner only)
- `create-conflict` - Generate scheduling conflict record
- `set-availability-window` - Define working hours per day of week
- `record-dst-transition` - Track DST change dates
- `generate-timezone-excuse` - Auto-generate conflict with explanation
- `deactivate-timezone` - Remove timezone from active registry

**Read-Only Functions:**
- `get-timezone` - Retrieve timezone configuration
- `get-conflict` - Fetch conflict details
- `calculate-time-difference` - Compute minutes between timezones
- `is-outside-availability` - Check if time falls outside working hours

## Technical Details

**Language:** Clarity (Stacks Blockchain)  
**Lines of Code:** 
- `justification-jukebox.clar`: 234 lines
- `timezone-tango.clar`: 276 lines
- **Total: 510 lines**

**Contract Validation:** ✅ Passes `clarinet check` with 0 errors

## Design Decisions

1. **No Cross-Contract Calls**: Contracts operate independently for maximum flexibility
2. **Owner-Protected Admin Functions**: Critical operations require contract owner authorization
3. **Uint-Based Timestamps**: Using block height for temporal tracking
4. **String-Ascii for Text**: Optimized for efficiency without Unicode overhead
5. **Credibility Penalties**: 10% reduction for repeated justification usage
6. **Timezone Offset Range**: -12 to +14 hours (covers all world timezones)

## Data Structures

### Justification Jukebox Maps
- `justifications` - Core justification data with metadata
- `user-justification-history` - Per-user usage tracking
- `category-stats` - Aggregate statistics by OKR category
- `user-preferences` - Individual user settings

### Timezone Tango Maps
- `timezones` - Timezone configurations with DST info
- `conflicts` - Generated scheduling conflict records
- `availability-windows` - User availability by day of week
- `dst-transitions` - Historical DST change dates

## Testing

Both contracts have accompanying test scaffolds:
- `tests/justification-jukebox.test.ts`
- `tests/timezone-tango.test.ts`

## Example Usage

### Register and Use a Justification
```clarity
;; Register (owner only)
(contract-call? .justification-jukebox register-justification
  "Critical sprint deadline requires focused deep work"
  u95
  "engineering-okr-q4")

;; Use justification
(contract-call? .justification-jukebox use-justification u0)
```

### Create Timezone Conflict
```clarity
;; Register timezones (owner only)
(contract-call? .timezone-tango register-timezone
  "America/Los_Angeles" -480 true -420 "North America")

(contract-call? .timezone-tango register-timezone
  "Europe/London" 0 true 60 "Europe")

;; Generate excuse
(contract-call? .timezone-tango generate-timezone-excuse
  "America/Los_Angeles"
  "Europe/London"
  u1698840000)
```

## Security Considerations

- All data stored on-chain is public and immutable
- Owner-only functions protected by `tx-sender` checks
- No private information should be stored in justification text
- Usage patterns are transparent and auditable

## Future Enhancements

- Integration with calendar APIs
- Machine learning-based justification generation
- Multi-signature admin controls
- Justification voting/rating system
- Advanced timezone conflict resolution algorithms

## Checklist

- [x] Contract code implemented with 150+ lines each
- [x] Syntax validation passes (`clarinet check`)
- [x] No cross-contract calls or trait usage
- [x] Proper Clarity data types used throughout
- [x] Owner protection on admin functions
- [x] Comprehensive inline documentation
- [x] Test scaffolds generated
- [x] README documentation complete
