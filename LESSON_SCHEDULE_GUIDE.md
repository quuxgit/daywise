# Lesson Schedule Feature Guide

## Overview

Added flexible lesson schedule system for students with templates, presets, bulk editing, and import/export.

## Features

### 1. Quick Presets
- **Shift 1**: 8:00 start, 45min lessons, 10/15min breaks
- **Shift 2**: 14:00 start, same structure
- One tap to load standard school schedule

### 2. Template System
- Create custom schedule once
- Save as reusable template
- Load saved templates anytime
- Delete unused templates with swipe

### 3. Automatic Summer Exclusion
- Toggle "Exclude Summer (June-August)"
- Events skip June/July/August automatically
- Works for next 5 years
- Perfect for school year schedules

### 4. Flexible Customization
- Custom start time
- Lesson duration (30-120 min, step 5)
- Individual break lengths after each lesson
- Select active days (Mon-Sun)
- Add/edit/delete lessons
- Assign location per lesson

### 5. Bulk Edit
- Find all events by exact title match
- Change title for all at once
- Update location for all
- Modify duration for all
- Preview matching events before applying

### 6. Import/Export
- Export template as JSON
- Copy to clipboard
- Share with friends
- Import template from JSON
- Paste and load instantly

## Usage

### Create Lesson Schedule

1. Tap **+** → **Create Lesson Schedule**
2. Choose quick action:
   - **Load Saved Template** - reuse existing
   - **Use Preset** - Shift 1 or 2
   - **Import/Export** - share templates
3. Configure:
   - Name (e.g., "Fall Semester 2024")
   - Start time
   - Lesson duration
   - Active days
4. Add lessons:
   - Tap **Add Lesson**
   - Tap lesson to edit title/location
   - Times calculated automatically
5. Set breaks:
   - Customize each break length
   - Default: 10/10/15/10/10/10 min
6. Options:
   - Choose category
   - Enable reminders
   - **Exclude Summer** (recommended for school)
   - **Save as Template** (to reuse)
7. Tap **Create**

### Bulk Edit Events

1. Tap **+** → **Bulk Edit Events**
2. Enter exact event title (e.g., "Mathematics")
3. Tap **Search**
4. Review matching events
5. Toggle changes:
   - New title
   - New location
   - New duration
6. Tap **Apply**

### Template Management

**Save:**
- Toggle "Save as Template" before creating
- Template stored locally

**Load:**
- "Load Saved Template" in quick actions
- Tap template to load
- Swipe left to delete

**Share:**
- "Import/Export" in quick actions
- "Copy Template as JSON"
- Send JSON to friends
- They paste in "Import from JSON"

## Examples

### High School Schedule (Shift 1)

```
Name: Fall 2024 Grade 10
Start: 8:00
Duration: 45 min
Days: Mon-Fri
Exclude Summer: ON

Lessons:
1. Mathematics (Room 201) - 8:00-8:45
2. Physics (Lab 3) - 8:55-9:40
3. English (Room 105) - 9:50-10:35
4. Break - 15 min
5. Chemistry (Lab 2) - 10:50-11:35
6. History (Room 302) - 11:45-12:30
7. PE (Gym) - 12:40-13:25

Breaks: [10, 10, 15, 10, 10]
```

### University Schedule

```
Name: Spring Semester CS
Start: 9:00
Duration: 90 min
Days: Mon, Wed, Fri
Exclude Summer: ON

Lessons:
1. Data Structures (Hall A) - 9:00-10:30
2. Algorithms (CS Lab) - 10:40-12:10
3. Database Systems (Hall B) - 13:00-14:30

Breaks: [10, 50, 10]
```

## Tips

1. **Use presets** for standard schedules
2. **Save template** for next semester
3. **Exclude summer** to avoid spam in June-August
4. **Bulk edit** to update all "Math" lessons at once
5. **Export template** to share with classmates
6. **Tap lesson** in setup to edit details
7. **Adjust breaks** individually for lunch/short breaks

## Technical Details

- Events created as recurring (weekly)
- Summer exceptions: June 1 - August 31 for current + 5 years
- Templates saved in App Group (shared with widget)
- Widget auto-updates on data changes
- JSON export includes all settings

## Widget Updates

Widget automatically refreshes when:
- Creating lesson schedule
- Bulk editing events
- App goes to background
- Saving/deleting events
- Changing categories/settings
