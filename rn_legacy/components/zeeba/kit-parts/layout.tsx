import React from 'react';
import { Animated, Platform, Pressable, ScrollView, StyleSheet, View, useWindowDimensions, type LayoutChangeEvent, type StyleProp, type ViewStyle, type ScrollViewInstance } from 'react-native';
import { BlurView } from 'expo-blur';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useRouter, useSegments } from 'expo-router';
import { DARK_MODE_ENABLED, font, colors, fonts, heights, layout, radii, shadows, space } from '../../../constants/zeebaUI';
import { useAuthStore } from '../../../stores/authStore';
import { isHumanName } from '../../../lib/humanName';
import { AnimatedPressable, usePressSpring } from './pressSpring';
import { haptics } from '../../../lib/haptics';
import { useTourTarget } from '../../../lib/tour';
import { Icon, type IconName } from '../../ui/Icon';
import { AddFieldChip, Button, type ButtonVariant } from './controls';
import { Quote, Txt } from './Txt';

// ---- Screen structure ---------------------------------------------------------------------

/**
 * Tab-root / pushed screen: safe-area top, canvas, large title (34/41) with an optional right
 * accessory ("+"), optional subtitle (greeting, 8 below the title), 20 gutter,
 * content capped at 600 wide. Pass `back` for pushed screens to show a BackChevron above the title.
 * Tab roots pass `left` (HeaderAvatar): it sits in the top-left corner with the title under it, and
 * `right` then moves up to the top-right corner of that same row.
 */
export function ScreenLarge({
  title, subtitle, left, right, back, children, scroll = true, contentStyle, scrollRef, footer, wide, brand, grouped,
}: {
  title: string;
  subtitle?: React.ReactNode;
  /** Top-left corner, above the title (the profile avatar on tab roots). */
  left?: React.ReactNode;
  right?: React.ReactNode;
  back?: { label: string; onPress?: () => void };
  children?: React.ReactNode;
  scroll?: boolean;
  contentStyle?: StyleProp<ViewStyle>;
  scrollRef?: React.RefObject<ScrollViewInstance | null>;
  /** Pinned under the scroll area (rare — e.g. a share bar). */
  footer?: React.ReactNode;
  /** Desktop web only: lets the content run to the shell's wider column (two-column screens). */
  wide?: boolean;
  /** Small ZEEBA HEALTH wordmark above the title (sign in / register), so the auth screens carry the brand. */
  brand?: boolean;
  /** iOS inset-grouped screens (Settings and its pages). Same canvas as every screen since 11 Nov 2026; kept so callers need not change. */
  grouped?: boolean;
}) {
  const scrollY = React.useRef(new Animated.Value(0)).current;
  const barOpacity = scrollY.interpolate({ inputRange: [36, 68], outputRange: [0, 1], extrapolate: 'clamp' });
  const head = (
    <View style={styles.head}>
      {back ? <BackChevron label={back.label} onPress={back.onPress} /> : null}
      {brand ? <Txt variant="caption" color={colors.accent} accessibilityElementsHidden importantForAccessibility="no-hide-descendants" style={{ fontSize: 13, letterSpacing: 3, fontWeight: '600', marginBottom: space.xs }}>ZEEBA HEALTH</Txt> : null}
      {left ? (
        <View style={styles.topRow}>
          {left}
          {right ? <View style={styles.right}>{right}</View> : null}
        </View>
      ) : null}
      <View style={styles.titleRow}>
        <Txt variant="largeTitle" accessibilityRole="header" numberOfLines={2} adjustsFontSizeToFit minimumFontScale={0.7} style={{ flexGrow: 1, flexShrink: 1, flexBasis: 150 }}>{title}</Txt>
        {right && !left ? <View style={styles.right}>{right}</View> : null}
      </View>
      {subtitle ? (
        typeof subtitle === 'string'
          ? <Txt variant="body" color={colors.ink2} style={{ marginTop: space.xs }}>{subtitle}</Txt>
          : <View style={{ marginTop: space.xs }}>{subtitle}</View>
      ) : null}
    </View>
  );
  return (
    <SafeAreaView edges={["top"]} role="main" style={styles.screen}>
      {scroll ? (
        <Animated.ScrollView
          ref={scrollRef as any}
          scrollEventThrottle={16}
          onScroll={Animated.event([{ nativeEvent: { contentOffset: { y: scrollY } } }], { useNativeDriver: Platform.OS !== 'web' })}
          contentContainerStyle={[styles.column, wide && { maxWidth: 1040 }, styles.scrollContent, contentStyle]}
          keyboardShouldPersistTaps="handled"
          keyboardDismissMode="interactive"
          automaticallyAdjustKeyboardInsets
          showsVerticalScrollIndicator={false}
        >
          {head}
          {children}
        </Animated.ScrollView>
      ) : (
        <View style={[styles.column, { flex: 1 }, contentStyle]}>
          {head}
          {children}
        </View>
      )}
      {scroll ? (
        <Animated.View style={[styles.navBar, Platform.OS === 'web' && { backgroundColor: colors.canvas }, { opacity: barOpacity }]} aria-hidden>
          {Platform.OS === 'web' ? null : <BlurView intensity={60} tint={DARK_MODE_ENABLED ? "systemChromeMaterial" : "systemChromeMaterialLight"} style={StyleSheet.absoluteFill} />}
          <Txt variant="headline" numberOfLines={1} style={styles.navTitle}>{title}</Txt>
        </Animated.View>
      ) : null}
      {footer ? <View style={[styles.column, wide && { maxWidth: 1040 }, styles.footer]}>{footer}</View> : null}
    </SafeAreaView>
  );
}

/** 48 avatar (initial) that opens Profile. Top-left on every tab, above the title (owner, 26 Nov 2026). */
/** Tab route name → its visible title, so Profile's BackChevron can name the tab it came from. */
const TAB_TITLES: Record<string, string> = { today: 'Today', timeline: 'Evidence', doctor: 'For my doctor' };

export function HeaderAvatar({ tour }: { /** Today only: the guided tour points at this one. */ tour?: boolean } = {}) {
  const router = useRouter();
  const segments = useSegments() as string[];
  const from = TAB_TITLES[segments[1] ?? ''] ?? 'Today';
  const name = useAuthStore((s) => s.profile?.display_name);
  const email = useAuthStore((s) => s.user?.email);
  const initial = ((isHumanName(name) ? name!.trim() : email)?.[0] ?? 'A').toUpperCase();
  const spring = usePressSpring(0.94);
  const target = useTourTarget(tour ? 'avatar' : null);
  return (
    <AnimatedPressable
      ref={target as any}
      onPress={() => { haptics.selection(); router.push({ pathname: '/(tabs)/profile', params: { from } } as any); }}
      onPressIn={spring.onPressIn}
      onPressOut={spring.onPressOut}
      hitSlop={4}
      accessibilityRole="button"
      accessibilityLabel="Profile and settings"
      accessibilityHint="Your details, reminders, app lock, privacy and account"
      style={[styles.avatar, { transform: [{ scale: spring.scale }] }]}
    >
      <Txt style={styles.avatarText}>{initial}</Txt>
      {/* A small gear on the corner says what this opens, without relying on the initial alone. */}
      <View style={styles.avatarGear} aria-hidden>
        <Icon name="settings" size={12} color={colors.ink2} />
      </View>
    </AnimatedPressable>
  );
}

/**
 * "‹ Today": the top-left way back, naming the screen it returns to. The same soft 48 pt pill as "‹ Back" on
 * the first-run screens (components/zeeba/onboarding/Scaffold.tsx), so going back looks the same everywhere.
 */
export function BackChevron({ label, onPress }: { label: string; onPress?: () => void }) {
  const router = useRouter();
  return (
    <Pressable
      onPress={onPress ?? (() => router.back())}
      accessibilityRole="button"
      accessibilityLabel={`Back to ${label}`}
      style={({ pressed }) => [styles.back, pressed && { opacity: 0.6 }]}
    >
      <Icon name="chevron-left" size={22} color={colors.ink} />
      <Txt numberOfLines={1} maxFontSizeMultiplier={1.4} style={styles.backText}>{label}</Txt>
    </Pressable>
  );
}

/** Section heading, title 24/30. */
export function SectionTitle({ title, right, style }: { title: string; right?: React.ReactNode; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[styles.sectionTitle, style]}>
      <Txt variant="title" accessibilityRole="header" numberOfLines={1} adjustsFontSizeToFit minimumFontScale={0.7} style={{ flexGrow: 1, flexShrink: 1, flexBasis: 150 }}>{title}</Txt>
      {right}
    </View>
  );
}

// ---- Cards --------------------------------------------------------------------------------

export type CardTone = 'default' | 'sunken' | 'selected' | 'error' | 'hero' | 'coral' | 'blue' | 'green' | 'plain';

// Depth (11 Nov 2026): white cards sit on the grey canvas with a soft two-layer shadow in light mode. On Midnight
// the same shadow is invisible against the near-black canvas, and the card's 1 px light edge (cardBorder) does the
// work instead. Plain strings: a box shadow cannot follow the appearance by itself, and does not need to here.
const DEPTH: { card: ViewStyle; hero: ViewStyle } = {
  card: { boxShadow: '0 1px 2px rgba(16,18,40,0.04), 0 6px 18px rgba(16,18,40,0.06)' },
  hero: { boxShadow: '0 1px 3px rgba(16,18,40,0.05), 0 14px 34px rgba(16,18,40,0.10)' },
};

const toneStyle = (tone: CardTone): ViewStyle => {
  switch (tone) {
    case 'sunken': return { backgroundColor: colors.sunken, borderColor: colors.sunken };
    case 'selected': case 'blue': return { backgroundColor: colors.accentTint, borderColor: colors.accentTint };
    case 'error': case 'coral': return { backgroundColor: colors.errorTint, borderColor: colors.error };
    case 'green': return { backgroundColor: colors.savedTint, borderColor: colors.savedTint };
    case 'hero': return DEPTH.hero;
    case 'plain': return {};
    default: return DEPTH.card;
  }
};

/**
 * White card, hairline border, radius 20, padding 20, soft resting shadow. `tone="hero"` swaps in the one
 * permitted soft shadow (Today hero / document preview only). `edge="clay"` draws the 4 px
 * bleeding edge on the left.
 */
export function Card({
  children, tone = 'default', edge, style, onLayout,
}: {
  children: React.ReactNode;
  tone?: CardTone;
  edge?: 'clay';
  style?: StyleProp<ViewStyle>;
  onLayout?: (e: LayoutChangeEvent) => void;
}) {
  return (
    <View onLayout={onLayout} style={[styles.card, toneStyle(tone), edge && styles.edgePad, style]}>
      {edge ? <View style={styles.clayEdge} /> : null}
      {children}
    </View>
  );
}

/** Tappable Card with a chevron-right (ink3, 20) and a pressed state. */
export function PressableCard({
  children, onPress, chevron = true, edge, accessibilityLabel, accessibilityHint, accessibilityActions, onAccessibilityAction, style,
}: {
  children: React.ReactNode;
  onPress: () => void;
  chevron?: boolean;
  edge?: 'clay';
  accessibilityLabel?: string;
  accessibilityHint?: string;
  /** Extra screen-reader actions (swipe up/down on the card); the default action is still onPress. */
  accessibilityActions?: { name: string; label: string }[];
  onAccessibilityAction?: (name: string) => void;
  style?: StyleProp<ViewStyle>;
}) {
  const spring = usePressSpring(0.98);
  return (
    <AnimatedPressable
      onPress={onPress}
      onPressIn={spring.onPressIn}
      onPressOut={spring.onPressOut}
      accessibilityRole="button"
      accessibilityLabel={accessibilityLabel}
      accessibilityHint={accessibilityHint}
      accessibilityActions={accessibilityActions}
      onAccessibilityAction={onAccessibilityAction ? (e: { nativeEvent: { actionName: string } }) => onAccessibilityAction(e.nativeEvent.actionName) : undefined}
      style={[styles.card, DEPTH.card, styles.pressable, edge && styles.edgePad, spring.pressed && { backgroundColor: colors.sunken }, style, { transform: [{ scale: spring.scale }] }]}
    >
      {edge ? <View style={styles.clayEdge} /> : null}
      <View style={{ flex: 1, minWidth: 0 }}>{children}</View>
      {chevron ? <Icon name="chevron-right" size={20} color={colors.ink3} /> : null}
    </AnimatedPressable>
  );
}

/**
 * The screen's one big number: a 48 pt numeral (omit `big` for a sentence-only state), a headline
 * line and a secondary sub-line. Pass `onPress` to make the whole card a PressableCard.
 */
export function HeroNumber({
  big, line, sub, onPress, accessibilityHint,
}: {
  big?: string;
  line: string;
  sub: string;
  onPress?: () => void;
  accessibilityHint?: string;
}) {
  // Under ~240 pt wide (200% text) 17 pt "appointment" no longer fits the column and breaks mid-word.
  const winW = useWindowDimensions().width;
  const narrow = winW < 240;
  // 320-wide phones: a smaller numeral tile lets the text sit beside it instead of dropping underneath.
  const compact = winW < 360 && winW >= 240;
  // SE-class heights: one row (small numeral + the line), no sub-line, so the capture prompt stays on the first screen.
  const short = useWindowDimensions().height < 640 && !narrow;
  const tile = short ? 48 : compact ? 60 : 76;
  const body = (
    <View style={{ flexDirection: 'row', flexWrap: 'wrap', alignItems: 'center', columnGap: space.md, rowGap: space.xxs }}>
      {big ? (
        <View style={{ minWidth: tile, height: tile, paddingHorizontal: space.sm, borderRadius: 20, backgroundColor: colors.accentTint, alignItems: 'center', justifyContent: 'center' }}>
          <Txt variant="numeral" style={short ? { fontSize: 28, lineHeight: 32 } : compact ? { fontSize: 36, lineHeight: 40 } : { fontSize: 48, lineHeight: 52 }}>{big}</Txt>
        </View>
      ) : null}
      {/* flexBasis lets the text drop under the numeral on very narrow screens instead of being squeezed to one letter wide. */}
      <View style={{ flexGrow: 1, flexShrink: 1, flexBasis: short ? 90 : 130, gap: space.xxs }}>
        <Txt variant="headline" style={narrow ? { fontSize: 15, lineHeight: 20 } : undefined}>{line}</Txt>
        {short ? null : <Txt variant="secondary">{sub}</Txt>}
      </View>
    </View>
  );
  if (!onPress) return <Card>{body}</Card>;
  return <PressableCard onPress={onPress} chevron={!narrow} accessibilityHint={accessibilityHint} accessibilityLabel={short ? `${big ?? ''} ${line}. ${sub}` : undefined}>{body}</PressableCard>;
}

/** Icon-in-a-plum-tint-circle + label tile, built to sit two across (flexBasis 48%); a one-tap shortcut. */
export function QuickTile({ label, icon, onPress }: { label: string; icon: IconName; onPress: () => void }) {
  const spring = usePressSpring();
  return (
    <AnimatedPressable
      onPress={() => { haptics.selection(); onPress(); }}
      onPressIn={spring.onPressIn}
      onPressOut={spring.onPressOut}
      accessibilityRole="button"
      accessibilityLabel={label}
      style={[styles.qtile, spring.pressed && { backgroundColor: colors.canvas }, { transform: [{ scale: spring.scale }] }]}
    >
      <View aria-hidden style={styles.qicon}><Icon name={icon} size={18} color={colors.accent} /></View>
      <Txt variant="secondary" style={{ flex: 1, color: colors.ink }} maxFontSizeMultiplier={1.4}>{label}</Txt>
    </AnimatedPressable>
  );
}

// ---- Rows & text helpers ------------------------------------------------------------------

/**
 * One row of "Here's what I noted" / entry detail: caption label (ink3), Sam's exact phrase in
 * the serif (optional), Zeeba Health's tidy value in body INK (grey label, ink content — V4), chevron
 * when tappable. When the
 * row is empty and `addLabel` is given, it shows an AddFieldChip instead ("+ Add where").
 */
export function NotedRow({
  label, quote, value, onPress, addLabel, first,
}: {
  label: string;
  quote?: string;
  value?: string;
  onPress?: () => void;
  addLabel?: string;
  /** Omit the top divider (first row in a card). */
  first?: boolean;
}) {
  const empty = !quote?.trim() && !value?.trim();
  const inner = (
    <>
      <View style={{ flex: 1, minWidth: 0, gap: space.xxs }}>
        <Txt variant="caption">{label}</Txt>
        {empty && addLabel ? null : (
          <>
            {quote?.trim() ? <Quote>{quote.trim()}</Quote> : null}
            {value?.trim() ? <Txt variant="body">{value.trim()}</Txt> : null}
          </>
        )}
      </View>
      {onPress && !(empty && addLabel) ? <Icon name="chevron-right" size={20} color={colors.ink3} /> : null}
    </>
  );
  const rowStyle = [styles.noted, !first && styles.notedDivider];
  if (empty && addLabel && onPress) {
    return (
      <View style={rowStyle}>
        <View style={{ flex: 1, gap: space.xxs }}>
          <Txt variant="caption">{label}</Txt>
          <AddFieldChip label={addLabel} onPress={onPress} />
        </View>
      </View>
    );
  }
  if (!onPress) return <View style={rowStyle}>{inner}</View>;
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      accessibilityLabel={[label, quote, value].filter(Boolean).join('. ')}
      accessibilityHint="Edit"
      style={({ pressed }) => [...rowStyle, pressed && { opacity: 0.7 }]}
    >
      {inner}
    </Pressable>
  );
}

/** Facts in secondary ink2 joined with " · " (empties skipped). */
export function FactLine({
  parts, numberOfLines, style,
}: { parts: (string | null | undefined | false)[]; numberOfLines?: number; style?: StyleProp<ViewStyle> }) {
  const text = parts.filter((p): p is string => Boolean(p && String(p).trim())).join(' · ');
  if (!text) return null;
  return <Txt variant="secondary" numberOfLines={numberOfLines} style={style as any}>{text}</Txt>;
}

/**
 * Calm empty state: one line in ink2, optional single action. No guilt. `illustration` is for a quiet, wordless SVG only.
 * `icon`: a 32 pt ink3 glyph above the line. `fill`: centre it vertically in the remaining
 * space (give the parent flex: 1 / flexGrow: 1) instead of hanging from the top (V30).
 */
export function EmptyState({
  message, action, icon, illustration, fill, style,
}: {
  message: string;
  /** Replaces the glyph with a decorative node (e.g. a ghost card). */
  illustration?: React.ReactNode;
  action?: { label: string; onPress: () => void };
  icon?: IconName;
  fill?: boolean;
  style?: StyleProp<ViewStyle>;
}) {
  return (
    <View style={[styles.empty, fill && styles.emptyFill, style]}>
      {illustration ?? (icon ? <Icon name={icon} size={32} color={colors.ink3} /> : null)}
      <Txt variant="body" color={colors.ink2} style={{ textAlign: 'center' }}>{message}</Txt>
      {action ? <Button label={action.label} onPress={action.onPress} style={{ alignSelf: 'stretch' }} /> : null}
    </View>
  );
}

/** App/system error (network, mic permission) — never about the body. */
export function InlineError({ message, onRetry, style }: { message: string; onRetry?: () => void; style?: StyleProp<ViewStyle> }) {
  if (!message) return null;
  return (
    <View style={[styles.error, style]} accessibilityRole="alert" accessibilityLiveRegion="assertive">
      <Icon name="alert-circle" size={20} color={colors.error} />
      <View style={{ flex: 1, gap: space.xxs }}>
        <Txt style={styles.errorText}>{message}</Txt>
        {onRetry ? <Button label="Try again" variant="text" align="start" onPress={onRetry} /> : null}
      </View>
    </View>
  );
}

export const SAFETY_TEXT = "If you feel very unwell or you’re worried, contact your GP, NHS 111 or 999.";

/** The fixed safety line (Profile + foot of the summary builder). Static: NEVER triggered by content. */
export function SafetyLine({ style }: { style?: StyleProp<ViewStyle> }) {
  return <Txt variant="secondary" style={[{ textAlign: 'center' }, style as any]}>{SAFETY_TEXT}</Txt>;
}

export interface ConfirmAction {
  label: string;
  onPress: () => void;
  variant?: ButtonVariant;
}

/**
 * In-page confirmation (use instead of Alert.alert, always). Up to 3 actions, stacked.
 * `tone="destructive"` (review 2, N21): a WHITE card with an error hairline; the destructive
 * action (variant 'destructive', or legacy 'primary') is a 48 error-outline button and the rest
 * are quiet text buttons beside it, all in one row — the confirm is clearly the main action, Cancel
 * is clearly the way out. Scroll it into view via onLayout.
 */
export function ConfirmCard({
  title, message, actions, tone = 'neutral', onLayout, style,
}: {
  title: string;
  message?: string;
  actions: ConfirmAction[];
  tone?: 'neutral' | 'destructive';
  onLayout?: (e: LayoutChangeEvent) => void;
  style?: StyleProp<ViewStyle>;
}) {
  const list = actions.slice(0, 3);
  const destructive = tone === 'destructive';
  const confirmIdx = destructive
    ? Math.max(0, list.findIndex((a) => a.variant === 'destructive' || a.variant === 'primary'))
    : -1;
  return (
    <Card onLayout={onLayout} style={[{ gap: space.md }, destructive && { borderColor: colors.error }, style]}>
      <View accessibilityRole="alert" style={{ gap: space.xxs }}>
        <Txt variant="headline">{title}</Txt>
        {message ? <Txt variant="secondary" color={colors.ink}>{message}</Txt> : null}
      </View>
      {destructive ? (
        <View style={styles.confirmRow}>
          {list.map((a, i) => (
            <Button
              key={a.label}
              label={a.label}
              variant={i === confirmIdx ? 'destructiveOutline' : 'text'}
              onPress={a.onPress}
              style={i === confirmIdx ? { flex: 1 } : { paddingHorizontal: space.md }}
            />
          ))}
        </View>
      ) : (
        <View style={{ gap: space.xs }}>
          {list.map((a) => (
            <Button key={a.label} label={a.label} variant={a.variant ?? 'secondary'} onPress={a.onPress} />
          ))}
        </View>
      )}
    </Card>
  );
}

/**
 * Small leading glyph + text row (entry cards' top line: "✎ Wed 24 Sep · 14:10"). The text is
 * caption meta (13 ink3, V11) so it never competes with the quote or fact line; pass
 * `variant="secondary"` for the old 15 ink2 look.
 */
export function GlyphLine({
  icon, text, clay, variant = 'caption',
}: { icon: IconName; text: string; clay?: boolean; variant?: 'caption' | 'secondary' }) {
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: space.xs }}>
      <Icon name={icon} size={20} color={clay ? colors.clay : colors.ink} />
      <Txt variant={variant} style={{ flexShrink: 1 }}>{text}</Txt>
    </View>
  );
}

const styles = StyleSheet.create({
  qtile: {
    flexBasis: '48%', flexGrow: 1, flexDirection: 'row', alignItems: 'center', gap: space.xs, minHeight: 56,
    paddingHorizontal: space.sm, paddingVertical: space.xs, borderRadius: radii.row + 4, backgroundColor: colors.surface,
    borderWidth: 1, borderColor: colors.cardBorder,
  },
  qicon: { width: 32, height: 32, borderRadius: 16, backgroundColor: colors.accentTint, alignItems: 'center', justifyContent: 'center' },
  screen: { flex: 1, backgroundColor: colors.canvas },
  column: { width: '100%', maxWidth: layout.maxContentWidth, alignSelf: 'center', paddingHorizontal: layout.gutter },
  // Ends clear of the toast zone, so a toast never sits over the last action (UX #30).
  scrollContent: { paddingBottom: heights.toastClearance },
  navBar: {
    position: 'absolute', top: 0, left: 0, right: 0, height: 44, alignItems: 'center', justifyContent: 'center',
    backgroundColor: Platform.OS === 'web' ? colors.tabBar : colors.tabBarTranslucent, borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: colors.borderStrong,
    pointerEvents: 'none',
  },
  navTitle: { maxWidth: '60%', textAlign: 'center' },
  head: { paddingTop: space.sm, marginBottom: space.xl },
  topRow: { flexDirection: 'row', alignItems: 'center', minHeight: 48, marginBottom: space.xs },
  titleRow: { flexDirection: 'row', flexWrap: 'wrap', alignItems: 'center', gap: space.xs, minHeight: 48 },
  right: { marginLeft: 'auto', flexDirection: 'row', alignItems: 'center', gap: space.xs, flexShrink: 0 },
  footer: { paddingVertical: space.sm, borderTopWidth: 1, borderTopColor: colors.hairline, backgroundColor: colors.canvas },
  // Sunken + ink2 (V31): plum is for actions/selection, so the header's only plum is "+".
  avatar: {
    width: 48, height: 48, borderRadius: radii.pill, backgroundColor: colors.surface,
    borderWidth: StyleSheet.hairlineWidth * 2, borderColor: colors.hairline, alignItems: 'center', justifyContent: 'center',
    boxShadow: '0 1px 2px rgba(16,18,40,0.06), 0 4px 10px rgba(16,18,40,0.06)',
  },
  avatarText: { ...font.semibold, fontSize: 17, lineHeight: 22, color: colors.ink },
  avatarGear: {
    position: 'absolute', right: -3, bottom: -3, width: 20, height: 20, borderRadius: 10, backgroundColor: colors.surface,
    borderWidth: StyleSheet.hairlineWidth * 2, borderColor: colors.hairline, alignItems: 'center', justifyContent: 'center',
    boxShadow: '0 1px 2px rgba(0,0,0,0.12)',
  },
  back: {
    height: 48, flexDirection: 'row', alignItems: 'center', gap: 2, alignSelf: 'flex-start', maxWidth: '100%',
    paddingLeft: space.xs, paddingRight: space.md, marginBottom: space.xs,
    borderRadius: radii.pill, backgroundColor: colors.surface, borderWidth: StyleSheet.hairlineWidth, borderColor: colors.hairline,
    boxShadow: '0 1px 2px rgba(0,0,0,0.05)',
  },
  backText: { ...font.semibold, fontSize: 16, lineHeight: 21, color: colors.ink, flexShrink: 1 },
  sectionTitle: { flexDirection: 'row', alignItems: 'center', gap: space.sm, marginBottom: space.sm },
  card: {
    backgroundColor: colors.surface, borderRadius: radii.card, borderWidth: 1, borderColor: colors.cardBorder,
    padding: space.md, overflow: 'hidden',
  },
  confirmRow: { flexDirection: 'row', alignItems: 'center', gap: space.xs },
  pressable: { flexDirection: 'row', alignItems: 'center', gap: space.sm, minHeight: 48 },
  edgePad: { paddingLeft: space.lg + 4 },
  clayEdge: { position: 'absolute', left: 0, top: 0, bottom: 0, width: 4, backgroundColor: colors.clay },
  noted: { flexDirection: 'row', alignItems: 'center', gap: space.sm, paddingVertical: space.sm, minHeight: 48 },
  notedDivider: { borderTopWidth: 1, borderTopColor: colors.hairline },
  empty: { alignItems: 'center', gap: space.lg, paddingVertical: space.xxxl },
  emptyFill: { flexGrow: 1, justifyContent: 'center', paddingBottom: 80 },
  error: {
    flexDirection: 'row', gap: space.xs, alignItems: 'flex-start', backgroundColor: colors.errorTint,
    borderRadius: radii.input, padding: space.md,
  },
  errorText: { ...font.medium, fontSize: 15, lineHeight: 20, color: colors.error },
});
