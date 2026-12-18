# Dashboard, Season, and Operations Design Specification

**Status:** Approved design baseline — 2026-12-16  
**Scope:** Local workspace dashboard, season selection, and production-cycle operations.

## 1. Workspace context

The current local application uses a single-user, local workspace model. Do not introduce organization/farm switching into the current local dashboard. The dashboard identifies the current farm/workspace and the selected active season.

## 2. Dashboard header

- Display the Farm name prominently.
- Display the currently selected active Season name in the workspace header.
- Place a downward chevron beside the Season name.
- Tapping the season selector opens the available season list.
- Selecting another season changes the active season context used by season-scoped dashboard summaries, operations, and relevant records.
- Do not confuse changing the selected season with creating, editing, or closing a season.

## 3. Activity / Production Cycle model

A Site may run multiple concurrent Activities / Production Cycles. The Activity is the primary operational context and attributable cost/output unit. Crop Season is a crop-specific cycle detail, not the universal cycle model for dairy, livestock, poultry, aquaculture, orchard or other activity types.

## 3A. Crop Season model

A Season is a production/operational cycle under the same local Farm Workspace. The model must support more than crop farming, including (but not limited to):
- Crop production
- Fish / aquaculture
- Dairy
- Goat / livestock
- Poultry
- Orchard / perennial production
- Other configurable production activities

Use a shared Season/Production Cycle concept with type-specific operational details. Do not force every activity type into crop-only fields.

For crop production, the crop cycle begins with the first production activity such as land preparation or nursery/seed sowing, continues through field operations and harvest, and includes bringing harvested produce into the farm's custody/storage. Sales and income collection may continue after production work is completed. Production completion must therefore not automatically close or hide the season's subsequent sales and financial activity.

## 4. Shared and type-specific modules

All season types share common capabilities:
- Operations/activity records
- Income and expenses
- Payments
- Receivables and payables
- Inventory / inputs where applicable
- Production/output records
- Sales where applicable
- Reports and summaries

Each production type may add its own specific workflows and fields. Keep the shared financial/accounting foundation independent from crop-specific operation screens.

## 5. Operations naming

Do not use **My Crop** as the generic dashboard/module label. Use **Operations** for the shared activity/operational area because the same workspace may manage non-crop activities such as dairy, fish, poultry, livestock, orchard, and services.

The operations list and detail forms may present type-specific labels and fields based on the selected production activity.

## 6. Season selection behavior

- The selector lists the seasons belonging to the current local workspace.
- The selected season is a UI/workspace context, not a separate farm or organization.
- Changing the selected season must not rewrite historical transaction ownership.
- Records that are intentionally workspace-wide or not season-scoped remain visible according to their own scope.
- Do not add Season-wise filtering to Party Management; Party browsing is based on All / Income / Expenses and its own filters.

## 7. Acceptance criteria

- Farm name is visible in the dashboard header.
- Active/selected season is visible with a dropdown affordance.
- The dropdown lists available seasons and selecting one updates season context.
- Season/Production Cycle supports crop, aquaculture, dairy, livestock, poultry, orchard, and extensible activity types.
- Crop production completion does not prevent later sales/income from being recorded against the same season.
- Generic activity navigation is labelled Operations, not My Crop.
- Shared financial capabilities are available across production types.
