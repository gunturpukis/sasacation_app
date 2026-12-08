---
name: Sasacation Design System v1.1
description: Sasacation v1.1 Design System based on Figma audit (1,817 nodes, Material
  3 role naming, 8 core components, and WCAG AA contrast compliance fixes).
colors:
  primary: '#006565'
  primary-container: '#008080'
  primary-tint: '#e3fffe'
  accent: '#ab3500'
  cta: '#fe6a34'
  on-cta-deep: '#5d1900'
  surface: '#fcf9f8'
  surface-low: '#f6f3f2'
  surface-container: '#f0eded'
  surface-high: '#eae7e7'
  surface-lowest: '#ffffff'
  on-surface: '#1b1c1c'
  on-surface-variant: '#3e4949'
  outline: '#6e7979'
  text-tertiary: '#5a6565'
  success: '#16a34a'
  success-text: '#15803d'
  surface-dim: '#dbdad9'
  surface-bright: '#fbf9f8'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f3f3'
  surface-container-high: '#e9e8e7'
  surface-container-highest: '#e3e2e2'
  inverse-surface: '#303030'
  inverse-on-surface: '#f2f0f0'
  outline-variant: '#bec9c8'
  surface-tint: '#0b6969'
  on-primary: '#ffffff'
  on-primary-container: '#92dfdf'
  inverse-primary: '#87d4d3'
  secondary: '#ab3500'
  on-secondary: '#ffffff'
  secondary-container: '#fe6a34'
  on-secondary-container: '#5d1900'
  tertiary: '#7c2400'
  on-tertiary: '#ffffff'
  tertiary-container: '#a43300'
  on-tertiary-container: '#ffc5b2'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#a3f0ef'
  primary-fixed-dim: '#87d4d3'
  on-primary-fixed: '#002020'
  on-primary-fixed-variant: '#004f4f'
  secondary-fixed: '#ffdbd0'
  secondary-fixed-dim: '#ffb59d'
  on-secondary-fixed: '#390c00'
  on-secondary-fixed-variant: '#832600'
  tertiary-fixed: '#ffdbd0'
  tertiary-fixed-dim: '#ffb59d'
  on-tertiary-fixed: '#390c00'
  on-tertiary-fixed-variant: '#832700'
  background: '#fbf9f8'
  on-background: '#1b1c1c'
  surface-variant: '#e3e2e2'
typography:
  font-family: Plus Jakarta Sans, sans-serif
  display:
    size: 32px
    line-height: 40px
    weight: '700'
  h1:
    size: 24px
    line-height: 32px
    weight: '700'
  title:
    size: 18px
    line-height: 24px
    weight: '600'
  body-lg:
    size: 16px
    line-height: 24px
    weight: '400'
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body:
    size: 14px
    line-height: 20px
    weight: '400'
  body-strong:
    size: 14px
    line-height: 20px
    weight: '600'
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  label:
    size: 12px
    line-height: 16px
    weight: '600'
  caption:
    size: 12px
    line-height: 16px
    weight: '400'
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  title-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
radii:
  sm: 4px
  md: 8px
  lg: 12px
  card: 16px
  modal: 24px
  full: 9999px
shadows:
  elevation-sm: 0 1px 2px rgba(0, 0, 0, 0.05)
  elevation-md: 0 4px 6px rgba(0, 0, 0, 0.10)
  elevation-lg: 0 10px 15px rgba(0, 0, 0, 0.10)
  elevation-xl: 0 20px 25px rgba(0, 0, 0, 0.10)
spacing:
  gutter: 20px
  scale:
  - 4px
  - 8px
  - 12px
  - 16px
  - 20px
  - 24px
  - 32px
  margin: 1.25rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 0.75rem
  space-lg: 1rem
  space-xl: 1.5rem
components:
  BottomNav:
    height: 80px
    elevation: elevation-lg
    slots:
    - Beranda
    - Jelajah
    - Sasa AI
    - Perjalanan
    - Profil
  AppHeader:
    height: 64px
    touch_target: 44px
    avatar_size: 40px
  Button:
    height_default: 48px
    height_cta: 56px
    radius: 16px
    variants:
    - primary
    - cta
    - tonal
    - text
  Card:
    radius: 24px
    elevation: elevation-sm
  ChipAndBadge:
    shape: pill
    chip_height: 32px
    badge_height: 24px
  PriceText:
    format: Rp X.XXX.XXX /satuan
    primary_color: '#ab3500'
    unit_color: '#5a6565'
  ListRow:
    height: 76px
    tile_size: 40px
    tile_radius: 12px
  SearchField:
    height: 48px
    icon_size: 20px
    touch_target: 44px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
---

# Sasacation Design System v1.1
Official Material 3 Token and Component Specification for Sasacation Travel OS.