# AddLevel Power Query Function

## Overview

`AddLevel` is a Power Query M function designed to add hierarchical outline levels to a task table. It nests existing tasks under new header rows while preserving and adjusting their outline depth. This is especially useful for project scheduling, task grouping, and structured reporting.

## Features

- Automatically detects and uses existing `"Outline Level"` values.
- Adds new parent headers with adjusted outline levels.
- Preserves relative depth of subtasks.
- Supports optional reversal of outline levels.

## Parameters


(tbl as table,
 headerTable as nullable table,
 headerText as nullable text,
 optional reverseOutlineOrder as nullable logical) as table
