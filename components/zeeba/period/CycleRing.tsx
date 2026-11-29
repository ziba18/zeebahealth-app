// "Where you are in your cycle": a ring of 28 days with a marker on her day (the cycle ring Flo and
// Clue use, without their predictions). Her day is a fact: days since the first day of the last
// period she logged. The four phases are the textbook 28-day pattern, NOT scaled to her cycle and
// not a reading of her body, and the words say so: "in a textbook cycle, day 12 falls in…", never
// "you are ovulating", never "fertile". Past day 28 the ring has no place for today, and says that.
import React from 'react';
import { View } from 'react-native';
import Svg, { Circle, Path, Text as SvgText } from 'react-native-svg';
import { Card, Txt } from '../kit';
import { fonts, space, useColors } from '../../../constants/zeebaUI';

export const TEXTBOOK_DAYS = 28;

export interface TextbookPhase { name: string; from: number; to: number }
export const PHASES: TextbookPhase[] = [
  { name: 'Period', from: 1, to: 5 },
  { name: 'Follicular', from: 6, to: 12 },
  { name: 'Ovulation', from: 13, to: 15 },
  { name: 'Luteal', from: 16, to: 28 },
];

export const phaseOn = (day: number): TextbookPhase | null => PHASES.find((p) => day >= p.from && day <= p.to) ?? null;

// Drawing box: the ring in the middle, phase names around it.
const W = 320;
const H = 250;
const CX = W / 2;
const CY = H / 2;
const R = 84;
const STROKE = 18;
const GAP = 2.5; // degrees left open at each end of a phase arc

/** A point on a circle of radius r; 0° is the top, angles run clockwise. */
function at(deg: number, r = R): { x: number; y: number } {
  const rad = ((deg - 90) * Math.PI) / 180;
  return { x: CX + r * Math.cos(rad), y: CY + r * Math.sin(rad) };
}

function arc(fromDeg: number, toDeg: number): string {
  const a = at(fromDeg);
  const b = at(toDeg);
  return `M ${a.x.toFixed(2)} ${a.y.toFixed(2)} A ${R} ${R} 0 ${toDeg - fromDeg > 180 ? 1 : 0} 1 ${b.x.toFixed(2)} ${b.y.toFixed(2)}`;
}

const PER_DAY = 360 / TEXTBOOK_DAYS;

export function CycleRing({
  day, bleedingToday,
}: {
  /** Days since the first day of her last logged period, counting that day as 1. */
  day: number;
  /** She logged bleeding today: the words use her own record first. */
  bleedingToday: boolean;
}) {
  const c = useColors();
  const onRing = day >= 1 && day <= TEXTBOOK_DAYS;
  const phase = onRing ? phaseOn(day) : null;
  const phaseWords = phase ? (phase.name === 'Period' ? 'the period' : `the ${phase.name.toLowerCase()} phase`) : '';
  const line = !onRing
    ? `The ring covers a textbook ${TEXTBOOK_DAYS} days, so it has no place for today. Longer gaps are common and worth showing your doctor.`
    : bleedingToday && phase!.name !== 'Period'
      ? `You logged bleeding today. In a textbook ${TEXTBOOK_DAYS}-day cycle, day ${day} falls in ${phaseWords}.`
      : `In a textbook ${TEXTBOOK_DAYS}-day cycle, day ${day} falls in ${phaseWords}.`;
  const dot = at((day - 0.5) * PER_DAY);

  return (
    <Card style={{ padding: space.md, gap: space.xs }}>
      <View
        accessible
        accessibilityRole="image"
        accessibilityLabel={`Cycle ring. Day ${day}. ${line}`}
      >
        <Svg width="100%" viewBox={`0 0 ${W} ${H}`} style={{ aspectRatio: W / H, maxHeight: 300, alignSelf: 'center' }}>
          {PHASES.map((p) => {
            const from = (p.from - 1) * PER_DAY + GAP;
            const to = p.to * PER_DAY - GAP;
            const here = phase?.name === p.name;
            const period = p.name === 'Period';
            // Clay is the app's bleeding colour, so only the period arc carries it; today's phase is the dark one.
            const stroke = period ? c.clay : here ? c.ink : c.hairline;
            const mid = (from + to) / 2;
            const label = at(mid, R + STROKE / 2 + 12);
            const anchor = Math.abs(label.x - CX) < 40 ? 'middle' : label.x > CX ? 'start' : 'end';
            return (
              <React.Fragment key={p.name}>
                <Path d={arc(from, to)} stroke={stroke} strokeOpacity={period && !here ? 0.4 : 1} strokeWidth={STROKE} strokeLinecap="round" fill="none" />
                <SvgText
                  fontFamily={fonts.regular}
                  x={label.x}
                  y={label.y + 4}
                  fontSize={12}
                  fontWeight={here ? '700' : '500'}
                  textAnchor={anchor}
                  fill={here ? c.ink : c.ink2}
                >
                  {p.name}
                </SvgText>
              </React.Fragment>
            );
          })}
          {onRing ? (
            <Circle cx={dot.x} cy={dot.y} r={STROKE / 2 + 3} fill={c.surface} stroke={c.ink} strokeWidth={3} />
          ) : null}
          <SvgText fontFamily={fonts.regular} x={CX} y={CY - 16} fontSize={12} fontWeight="600" textAnchor="middle" fill={c.ink2}>DAY</SvgText>
          <SvgText fontFamily={fonts.rounded} x={CX} y={CY + 22} fontSize={46} fontWeight="700" textAnchor="middle" fill={c.ink}>{String(day)}</SvgText>
          {phase ? (
            <SvgText fontFamily={fonts.regular} x={CX} y={CY + 42} fontSize={12} fontWeight="600" textAnchor="middle" fill={c.ink2}>{phase.name}</SvgText>
          ) : null}
        </Svg>
      </View>
      <Txt variant="secondary" color={c.ink} style={{ textAlign: 'center' }}>{line}</Txt>
      <Txt variant="caption" color={c.ink2} style={{ textAlign: 'center' }}>
        A textbook pattern, not a reading of your body. Real cycles differ. Don’t use it to plan or avoid pregnancy.
      </Txt>
    </Card>
  );
}
