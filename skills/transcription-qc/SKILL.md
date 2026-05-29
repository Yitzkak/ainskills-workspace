---
name: transcription-qc
description: Quality check transcription files for common errors, formatting issues, and consistency problems
emoji: 📝
version: 1.0.0
author: Custom Skill
tags:
  - transcription
  - quality-control
  - text-processing
dependencies:
  bins: []
  env: []
  config: []
---

# Transcription Quality Check Skill

Use this skill when the user needs to review, check, or validate transcription files for quality issues.

## When to Use This Skill

Trigger this skill when the user:
- Asks to "check this transcript" or "review my transcription"
- Mentions quality control, QC, or proofreading for audio transcripts
- Wants to find common transcription errors
- Needs to validate timestamp formatting
- Asks about speaker label consistency
- Wants to check for incomplete sentences or fragments

## What This Skill Does

This skill analyzes transcription text and identifies:

1. **Timestamp Issues**
   - Malformed timestamps (should be HH:MM:SS or MM:SS format)
   - Missing timestamps where expected
   - Timestamps out of chronological order

2. **Speaker Label Problems**
   - Inconsistent speaker naming (e.g., "Speaker 1" vs "Speaker1" vs "S1")
   - Missing speaker labels in multi-speaker transcripts
   - Undefined speaker labels

3. **Common Transcription Errors**
   - Incomplete sentences or fragments
   - Repeated words (e.g., "the the")
   - Common mishearings (e.g., "could of" instead of "could have")
   - Inconsistent capitalization
   - Missing punctuation at sentence ends

4. **Formatting Consistency**
   - Mixed line break patterns
   - Inconsistent spacing around timestamps
   - Irregular paragraph structure

## How to Use

**Basic usage:**
```
Check this transcript for errors:
[paste transcript text]
```

**Focused check:**
```
Review timestamps in this file
Look for speaker label issues
Find incomplete sentences
```

**Batch processing:**
```
Check all transcripts in /path/to/folder
```

## Output Format

The skill will provide:
- Summary count of issues found by category
- Specific line numbers or timestamps where issues occur
- Suggested corrections for common errors
- Overall quality score (if applicable)

## Example

**Input:**
```
00:01 Speaker1: Hello and welcome to the the show.
00:15 speaker 1: Today we're discussing
00:45 Speaker2: That sounds great
01:20 Speaker1: could of been better
```

**Output:**
```
Quality Check Results:
━━━━━━━━━━━━━━━━━━━━

Issues Found: 5

SPEAKER LABELS (3 issues)
- Line 2: Inconsistent capitalization "speaker 1" vs "Speaker1"
- Line 4: Inconsistent spacing "Speaker2" (no space before name)
- Overall: 2 different formats detected

TEXT ERRORS (2 issues)
- Line 1: Repeated word "the the"
- Line 4: Common error "could of" → should be "could have"

FORMATTING (1 issue)
- Line 2: Incomplete sentence (no ending punctuation)

Suggested Corrections:
1. Standardize speaker labels to "Speaker 1:", "Speaker 2:"
2. Line 1: Remove duplicate "the"
3. Line 4: Change "could of" to "could have"
```

## Notes

- This skill works with plain text transcripts, SRT files, and VTT files
- For large files (>10,000 lines), processing may take a few moments
- The skill does NOT modify the original file unless explicitly requested
- Quality thresholds can be adjusted based on use case (podcast vs legal transcription)

## Advanced Options

You can customize the strictness level:
- **Strict mode**: Flags even minor inconsistencies (legal/medical transcription)
- **Standard mode**: Common issues only (default)
- **Lenient mode**: Only critical errors (casual podcast transcripts)

To enable strict mode:
```
Check this transcript with strict quality rules
```
