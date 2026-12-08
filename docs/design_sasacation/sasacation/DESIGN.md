---
name: Sasacation
colors:
  surface: '#fcf9f8'
  surface-dim: '#dcd9d9'
  surface-bright: '#fcf9f8'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f6f3f2'
  surface-container: '#f0eded'
  surface-container-high: '#eae7e7'
  surface-container-highest: '#e5e2e1'
  on-surface: '#1b1c1c'
  on-surface-variant: '#3e4949'
  inverse-surface: '#303030'
  inverse-on-surface: '#f3f0ef'
  outline: '#6e7979'
  outline-variant: '#bdc9c8'
  surface-tint: '#006a6a'
  primary: '#006565'
  on-primary: '#ffffff'
  primary-container: '#008080'
  on-primary-container: '#e3fffe'
  inverse-primary: '#76d6d5'
  secondary: '#ab3500'
  on-secondary: '#ffffff'
  secondary-container: '#fe6a34'
  on-secondary-container: '#5d1900'
  tertiary: '#00665a'
  on-tertiary: '#ffffff'
  tertiary-container: '#008173'
  on-tertiary-container: '#e4fff8'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#93f2f2'
  primary-fixed-dim: '#76d6d5'
  on-primary-fixed: '#002020'
  on-primary-fixed-variant: '#004f4f'
  secondary-fixed: '#ffdbd0'
  secondary-fixed-dim: '#ffb59d'
  on-secondary-fixed: '#390c00'
  on-secondary-fixed-variant: '#832600'
  tertiary-fixed: '#79f7e3'
  tertiary-fixed-dim: '#59dbc7'
  on-tertiary-fixed: '#00201c'
  on-tertiary-fixed-variant: '#005047'
  background: '#fcf9f8'
  on-background: '#1b1c1c'
  surface-variant: '#e5e2e1'
typography:
  display-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  title-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  baseline: 4px
  gutter: 16px
  margin-mobile: 20px
  section-gap: 28px
---

## Brand & Style

The design system embodies a **Modern Tropical** aesthetic, blending the serene purity of island waters with the energetic warmth of a coastal sunset. The brand personality is adventurous yet reliable, focused on providing a seamless transition from vacation dreaming to instant booking.

The visual style is **Corporate / Modern** with a **Tactile** edge. It utilizes a clean, airy layout with generous whitespace, high-quality imagery, and smooth, oversized border radii that feel friendly and approachable. Subtle glassmorphism and depth through tonal layering create a sophisticated mobile experience that feels both premium and functional.

**Key Brand Attributes:**
- **Atmosphere:** Clean, vibrant, and inviting.
- **Tone:** Professional yet optimistic and energetic.
- **Visual Strategy:** Large imagery, floating modules, and soft elevations to simulate depth and interactivity.

## Colors

The palette is inspired by the landscape of Lombok, balancing cool aquatic tones with warm sun-drenched accents.

- **Primary (Teal Lombok):** Used for core brand identity, primary actions, and active navigation states.
- **Secondary (Sunset Orange):** Reserved for high-conversion CTAs, promotional highlights, and "hero" actions.
- **Tertiary (Lagoon Teal):** Applied to AI features ("Sasa AI") and specialized category tags.
- **Neutral (Midnight & Mist):** The foundation uses `#F8F9FA` for page backgrounds to allow pure white containers to pop, with `#212121` ensuring high-contrast legibility for all primary text.

**Functional Accents:**
- **Success:** `#1B8A5A` for badges and "top-rated" indicators.
- **Error/Love:** `#EA4335` for alerts and active wishlist states.
- **Rating:** `#FFC107` exclusively for star ratings and reviews.

## Typography

The typography uses **Plus Jakarta Sans** across all levels to maintain a soft, modern, and welcoming feel. The hierarchy is strictly enforced to ensure clarity in information-dense booking flows.

- **Headlines:** Use Bold (700) weights to provide clear section anchoring.
- **Body:** Use Regular (400) for narrative and data, with SemiBold (600) reserved for emphasis or button labels.
- **Labels:** Small labels are set in Bold with a slight tracking (letter spacing) increase to ensure readability at small sizes on mobile displays.

## Layout & Spacing

The system follows a **fluid grid** model optimized for mobile-first interaction. It utilizes an 8pt (4px baseline) rhythm to maintain consistent vertical and horizontal pacing.

- **Margins:** 20px edge paddings on mobile to ensure content doesn't feel cramped against the bezel.
- **Grids:**
  - **Category Grid:** 3-column layout for quick selection.
  - **Destination Grid:** 2-column layout for visual exploration.
- **Safe Areas:** Generous internal card padding (16px–24px) is required to maintain the "relaxed" vacation vibe and prevent information density fatigue.

## Elevation & Depth

Hierarchy is established through **Tonal Layers** and **Ambient Shadows**.

- **Surface Tiers:** The app background sits at the lowest level (`#F8F9FA`). Content cards sit on top in pure white (`#FFFFFF`).
- **Shadows:** Use extremely soft, low-opacity shadows (Color: Black, Opacity: 5%, Blur: 10px, Offset: Y=2) to lift cards without creating harsh edges.
- **Overlays:** Floating search bars and "sticky" bottom bars use a higher elevation (6dp) to signify they are always accessible above the scrolling content.
- **Glassmorphism:** Navigation icons and secondary buttons placed over images should use a semi-transparent white backing with a backdrop blur for contrast.

## Shapes

The shape language is consistently **Rounded**, reflecting a friendly and organic island theme.

- **Standard Elements:** Buttons and form fields utilize a base 15px radius.
- **Containers:** Large content cards and bottom sheets use a 20px to 25px radius on top corners to emphasize a "soft" tactile feel.
- **Badges:** Rating and price badges are pill-shaped for high distinctiveness against rectangular card imagery.

## Components

### Buttons
- **Primary:** Solid Teal (`#008080`), White text, 15px radius.
- **Hero CTA:** Solid Orange (`#FF6B35`) for high-priority booking actions.
- **FAB:** Circular Teal button centered in the bottom nav for the "Sasa AI" assistant.

### Cards
- **Product Cards:** Feature full-bleed images with 20px rounded corners. Use a bottom-up gradient fade (Black 0% to 65% opacity) to ensure white text overlay is legible.
- **Search Card:** Floating white container with a 16px radius, sitting prominently over hero headers.

### Inputs
- **Form Fields:** Light grey background (`#F8F9FA`) with no border in resting state. On focus, apply a 1.5px solid Teal border. 15px rounded corners are mandatory.

### AI Assistant (Sasa AI)
- **Chat Bubbles:** Asymmetric rounding (18px on three corners, 4px on the "tail").
- **User Messages:** Teal background with white text.
- **AI Messages:** Light mist background with dark text.

### Navigation
- **Bottom Bar:** Material 3 style with a docked notched FAB. Active icons use the Primary Teal; inactive icons use Slate Gray.
- **Glass AppBars:** Circular icon buttons (36x36px) with 12px radius, utilizing backdrop blur when placed over photography.