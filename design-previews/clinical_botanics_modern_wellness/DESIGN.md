---
name: Clinical Botanics & Modern Wellness
colors:
  surface: '#f9faf6'
  surface-dim: '#d9dad7'
  surface-bright: '#f9faf6'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f3f4f0'
  surface-container: '#edeeea'
  surface-container-high: '#e7e9e5'
  surface-container-highest: '#e2e3df'
  on-surface: '#1a1c1a'
  on-surface-variant: '#3f4944'
  inverse-surface: '#2e312f'
  inverse-on-surface: '#f0f1ed'
  outline: '#6f7974'
  outline-variant: '#bfc9c2'
  surface-tint: '#246a53'
  primary: '#004230'
  on-primary: '#ffffff'
  primary-container: '#105b45'
  on-primary-container: '#8cd1b4'
  inverse-primary: '#90d4b8'
  secondary: '#3d6751'
  on-secondary: '#ffffff'
  secondary-container: '#bceace'
  on-secondary-container: '#416b55'
  tertiary: '#333e00'
  on-tertiary: '#ffffff'
  tertiary-container: '#485600'
  on-tertiary-container: '#b7cd57'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#abf1d4'
  primary-fixed-dim: '#90d4b8'
  on-primary-fixed: '#002116'
  on-primary-fixed-variant: '#00513c'
  secondary-fixed: '#bfedd1'
  secondary-fixed-dim: '#a4d1b6'
  on-secondary-fixed: '#002113'
  on-secondary-fixed-variant: '#254f3a'
  tertiary-fixed: '#d6ed73'
  tertiary-fixed-dim: '#bbd15a'
  on-tertiary-fixed: '#181e00'
  on-tertiary-fixed-variant: '#3f4c00'
  background: '#f9faf6'
  on-background: '#1a1c1a'
  surface-variant: '#e2e3df'
typography:
  display-lg:
    fontFamily: IBM Plex Sans
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 44px
    letterSpacing: -0.02em
  display-lg-mobile:
    fontFamily: IBM Plex Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.01em
  headline-lg:
    fontFamily: IBM Plex Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: IBM Plex Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  title-lg:
    fontFamily: IBM Plex Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  title-md:
    fontFamily: IBM Plex Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 22px
  body-lg:
    fontFamily: IBM Plex Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: IBM Plex Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: IBM Plex Sans
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: IBM Plex Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 18px
  label-md:
    fontFamily: IBM Plex Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: IBM Plex Sans
    fontSize: 11px
    fontWeight: '600'
    lineHeight: 14px
    letterSpacing: 0.03em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-tablet: 1.5rem
  gutter-desktop: 2rem
  margin: 1rem
  margin-tablet: 1.5rem
  margin-desktop: 3rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style
The design system bridges clinical precision with warm, botanical apothecary luxury for an upscale bilingual (Arabic and English) health and wellness commerce platform. It speaks to health-conscious individuals and families seeking verified authenticity, frictionless medication fulfillment, and high-tier personal care. 

The aesthetic is **High-End Editorial Healthcare Minimalism**:
- Clean, open, airy layouts grounded in soft natural alabaster rather than sterile cold whites.
- Deep, restorative forest and botanical greens balanced by high-visibility energetic lime micro-accents for modern digital vitality.
- Bi-directional visual symmetry across Latin (LTR) and Arabic (RTL) typography, ensuring identical cognitive weight, readability, and structural prestige across both scripts.
- Refined tactile micro-surfaces that convey clinical reassurance and effortless prestige.

## Colors
The palette balances restorative botanical tones with clinical authority and functional accessibility:

- **Primary (`#105B45` - Forest Green)**: Anchors key actions, master app bars, primary CTA surfaces, and brand identification.
- **Deep Primary (`#0A4434` - Deep Green)**: Used for active states, pressed interactive elements, high-emphasis icons, and structural headers.
- **Secondary (`#B9E7CB` - Mint Green)**: Soft informational badges, verified prescription validation fills, secondary chip selection, and gentle surface highlights.
- **Accent (`#D6ED73` - Lime Accent)**: Reserved strictly for micro-focal points: active cart counters, live order tracking alerts, promotional indicators, and verified status dots.
- **Background (`#F7F8F4` - Soft Cream / Alabaster)**: Primary canvas backdrop across the mobile viewport, delivering warmth and reducing screen glare.
- **Surface Pure White (`#FFFFFF`)**: Product tiles, prescription upload cards, modals, and input fields for crisp contrast over alabaster.
- **Text Primary (`#17231E` - Dark Obsidian)**: Deeply pigmented organic black for body and title text, guaranteeing WCAG AAA compliance.
- **Text Secondary (`#6B7770` - Secondary Slate)**: For dosage metadata, timestamps, secondary navigation labels, and structural dividers.

## Typography
Typographic execution is anchored by IBM Plex Sans and its localized companion IBM Plex Sans Arabic. The type system prioritizes legibility of pharmaceutical names, dosages, active ingredients, and clinical guidance.

### Script & Direction Rules
- **Bi-Directional Harmonization**: When rendering Arabic, maintain proportional line-height scaling (line-height increases by ~4-8% dynamically for Arabic scripts) to accommodate ascenders and descenders without clipping diacritics.
- **Weight Pairing**: Headlines rely on SemiBold (600) and Bold (700) weights to present authoritative clarity without feeling aggressive. Secondary product details and clinical instructions reside strictly in Regular (400) and Medium (500).
- **Tabular Figures**: For pricing, dosage units (e.g., "500 mg", "10 ml"), and SKU codes, utilize tabular numbers to ensure neat alignment across cart sheets and invoice breakdowns.

## Layout & Spacing
The layout system follows a rigorous 8-point spatial model. Elements and spatial gaps are multiples of 4px or 8px (`0.25rem`, `0.5rem`, `1rem`, `1.5rem`, `2rem`), ensuring consistency across screen densities.

### Breakpoints & Grid Structure
- **Mobile (< 600px)**: 4-column fluid grid. Screen margin is `1rem` (16px), column gutters are `1rem` (16px). Bottom navigation bars and floating order sheets hug screen boundaries with a `16px` inner inset padding.
- **Tablet (600px – 1024px)**: 8-column fluid grid. Screen margins scale to `1.5rem` (24px) with `1.5rem` gutters. Product listings transition from 2-column cards to 3 or 4-column layouts.
- **Desktop / Web Experience (> 1024px)**: 12-column grid constrained to a maximum content width of `1280px`. Margins are centered, gutters are `2rem` (32px).

### Reflow & Density
Touch targets for mobile interactions strictly adhere to a minimum size of 48x48px. Dense clinical information (such as pharmacological interactions) uses `space-xs` and `space-sm` for related item coupling, separated from distinct interactive modules by `space-lg`.

## Elevation & Depth
Depth conveys physical luxury and clinical tidiness through soft multi-layered ambient shadows, tinted directly with the forest green brand hue rather than neutral gray:

- **Level 0 (Flat / Canvas)**: `#F7F8F4` Alabaster surface. No elevation. Used for general screen background and inactive regions.
- **Level 1 (Card & Module Resting)**: `#FFFFFF` Pure White surface with ambient drop shadow: `0 2px 8px -2px rgba(16, 91, 69, 0.06), 0 1px 3px rgba(16, 91, 69, 0.04)`. Outlined with a hairline border (`1px solid rgba(23, 35, 30, 0.06)`).
- **Level 2 (Interactive Floating & Sticky Bars)**: Navigation bars, active prescription scan cards, and bottom checkout rails: `0 8px 24px -4px rgba(16, 91, 69, 0.08), 0 4px 8px -2px rgba(16, 91, 69, 0.03)`.
- **Level 3 (Modals & Bottom Drawers)**: Prescription preview dialogs, filter sheets, and alert dialogues: `0 16px 36px -6px rgba(10, 68, 52, 0.16)`. Accompanied by a `rgba(23, 35, 30, 0.4)` backdrop scrim.
- **Tactile Pressed State**: Active taps on cards and buttons slightly reduce shadow to `0 1px 2px rgba(16, 91, 69, 0.12)` with a slight scale transform (`scale(0.98)`).

## Shapes
A roundedness value of `2` provides a soft, friendly, and human-centric medical touch while maintaining architectural stability.

- **Standard Cards & Surfaces**: Radius of `16px` to `20px` (`rounded-lg` / `rounded-xl`).
- **Interactive Controls (Buttons & Inputs)**: Standard radius of `14px` to `16px`, providing comfortable finger contact frames.
- **Status Tags & Pill Chips**: Full capsule roundness (`9999px`) for category pills, active ingredient tags, and status ribbons.
- **Visual Continuity**: Image thumbnails for pharmaceuticals and wellness items match the surrounding card curvature via nested concentric radiuses (outer `16px` -> inner media `12px`).

## Components

### Buttons
- **Primary Button**: Solid `#105B45` Forest Green fill, `#FFFFFF` text, `16px` rounded corners, height 52px on mobile. Active state shifts to Deep Green `#0A4434`.
- **Secondary Button**: `#B9E7CB` Mint Green background with `#0A4434` text; used for non-critical flow actions (e.g., "Add Refill", "Consult Pharmacist").
- **Accent Action**: Used for urgent call-to-actions (e.g., "Upload Prescription Now"); `#D6ED73` background with `#17231E` text.
- **Ghost/Tertiary**: Transparent fill with `1.5px` border in `#105B45`, text in `#105B45`.

### Chips & Badges
- **Status Badge (Verified / In Stock)**: Pill-shaped (`rounded-full`), `#B9E7CB` background with `#0A4434` text, prepended by a 6px circular dot in `#105B45`.
- **Prescription Tag**: Capsule badge with `#D6ED73` background and `#17231E` text for "Rx Required" tags.
- **Filter Chips**: Height 36px, `rounded-full`, white fill with `1px solid rgba(23, 35, 30, 0.1)` when inactive; `#105B45` with `#FFFFFF` text when selected.

### Product & Medication Cards
- **Structure**: `#FFFFFF` background, `16px` to `20px` rounded corners, Level 1 ambient elevation.
- **Layout**: Top-right (or top-left for Arabic) pill badge indicating availability or prescription status. Product imagery centered with subtle padding. Bottom section contains bilingual drug/brand name, dosage specification in Secondary Slate (`#6B7770`), and bold price in Dark Obsidian (`#17231E`). Includes a quick `+` add-to-bag circular button in Forest Green.

### Input Fields & Search
- **Default State**: Pure white fill with `1.5px` border in `rgba(23, 35, 30, 0.12)`, height 52px, `14px` border radius, placeholder in `#6B7770`.
- **Focused State**: Border shifts to `#105B45` with a subtle focus glow (`0 0 0 3px rgba(185, 231, 203, 0.45)`).
- **Search Bar**: Includes integrated search icon, quick clear button, and barcode/prescription scanner icon button styled in `#105B45`.

### Checkboxes & Radio Controls
- **Checkboxes**: `20x20px` square with `6px` radius. Inactive: `2px` outline in `#6B7770`. Selected: Solid `#105B45` fill with pure white tick checkmark.
- **Radio Buttons**: `20x20px` outer circle with `2px` border in `#105B45`. Selected state shows an inner concentric dot of `#105B45` (10px diameter) over white background.

### Prescription Upload Tile (Domain Component)
- Dashed border card (`1.5px` dashed `#105B45`) on an ultra-light mint tint (`rgba(185, 231, 203, 0.2)`). Displays an upload cloud icon, bold title ("Upload Doctor's Prescription / أرفق الوصفة الطبية"), and an instant processing reassurance pill badge.