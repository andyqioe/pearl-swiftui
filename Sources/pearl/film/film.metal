/*
 * The film of soap water, in two passes.
 * paint_sheets draws the soft folds at a quarter of the size. paint_film draws the light on top of them.
 * Colors are linear sRGB. Positions are in points of the screen, and y points down.
 */
#include <metal_stdlib>
using namespace metal;

/* The same layout as FilmFrame in film_frame.swift. */
struct FilmFrame {
  float2 size;     /* of the view */
  float2 burst;    /* place of the light */
  float unit;      /* points in one unit of the pattern */
  float time_s;
  float warmth;
  float bubbles;
  float calm;
  float limit;     /* luminance that the film must reach by day, and must not pass by night */
  float glare;     /* luminance above the limit that the light can have by night */
  float is_night;
  float3 teal;
  float3 mauve;
  float3 pearl;
  float3 peach;
  float3 gold;
  float3 ember;
  float3 veil;
  float3 shade;    /* brightness of the rainbows */
  float3 lamp;     /* brightness of the burst and the lines of light */
};

struct Pixel {
  float4 corner [[position]];
  float2 place;    /* in points of the view */
};

/* One triangle that covers the target. */
vertex Pixel cover_target(uint index [[vertex_id]], constant FilmFrame &frame [[buffer(0)]]) {
  float2 corner = float2((index << 1) & 2, index & 2);
  Pixel pixel;
  pixel.corner = float4(corner.x * 2.0 - 1.0, 1.0 - corner.y * 2.0, 0.0, 1.0);
  pixel.place = corner * frame.size;
  return pixel;
}

/* ---- noise and color ---- */

/* The three hash functions are from "Hash without Sine" by David Hoskins, MIT license: https://www.shadertoy.com/view/4djSRW */
static float hash_cell(float2 cell) {
  float3 seed = fract(cell.xyx * 0.1031);
  seed += dot(seed, seed.yzx + 33.33);
  return fract((seed.x + seed.y) * seed.z);
}

static float2 hash_pair(float2 cell) {
  float3 seed = fract(cell.xyx * float3(0.1031, 0.1030, 0.0973));
  seed += dot(seed, seed.yzx + 33.33);
  return fract((seed.xx + seed.yz) * seed.zy);
}

static float hash_solid(float3 cell) {
  float3 seed = fract(cell * 0.1031);
  seed += dot(seed, seed.zyx + 31.32);
  return fract((seed.x + seed.y) * seed.z);
}

/* Smooth 3D noise, 0 to 1. */
static float noise_solid(float3 point) {
  float3 cell = floor(point);
  float3 blend = fract(point);
  blend = blend * blend * blend * (blend * (blend * 6.0 - 15.0) + 10.0);
  float2 step = float2(0.0, 1.0);
  float4 near = float4(
    hash_solid(cell + step.xxx), hash_solid(cell + step.yxx),
    hash_solid(cell + step.xyx), hash_solid(cell + step.yyx));
  float4 far = float4(
    hash_solid(cell + step.xxy), hash_solid(cell + step.yxy),
    hash_solid(cell + step.xyy), hash_solid(cell + step.yyy));
  float4 slab = mix(near, far, blend.z);
  float2 row = mix(slab.xz, slab.yw, blend.x);
  return mix(row.x, row.y, blend.y);
}

static float measure_luma(float3 color) {
  return dot(color, float3(0.2126, 0.7152, 0.0722));
}

/* The same numbers as in spectrum.swift. */
constant int SPECTRUM_STEPS = 512;
constant float MAX_PATH_NM = 2000.0;

/* Color of a thin film for one path difference. */
static float3 read_spectrum(constant float3 *spectrum, float path_nm) {
  float place = saturate(path_nm / MAX_PATH_NM) * float(SPECTRUM_STEPS - 1);
  int step = min(int(place), SPECTRUM_STEPS - 2);
  return mix(spectrum[step], spectrum[step + 1], place - float(step));
}

/* The two colors of the pearl: aqua at 0, coral at 1. Between them they mix to grey. */
static float3 read_pearl(constant float3 *spectrum, float share) {
  return mix(read_spectrum(spectrum, 735.0), read_spectrum(spectrum, 962.0), share);
}

/* Four taps make a smooth cubic filter, so a small image has no blocks when it is large. */
static float3 sample_cubic(texture2d<float> source, float2 spot) {
  constexpr sampler smooth(filter::linear, address::clamp_to_edge);
  float2 size = float2(source.get_width(), source.get_height());
  float2 texel = spot * size - 0.5;
  float2 part = fract(texel);
  float2 base = floor(texel) + 0.5;
  float2 part2 = part * part;
  float2 part3 = part2 * part;
  float2 low = (1.0 - part) * (1.0 - part) * (1.0 - part) / 6.0;
  float2 mid = (3.0 * part3 - 6.0 * part2 + 4.0) / 6.0;
  float2 high = part3 / 6.0;
  float2 left_share = low + mid;
  float2 right_share = 1.0 - left_share;
  float2 left_spot = (base - 1.0 + mid / left_share) / size;
  float2 right_spot = (base + 1.0 + high / right_share) / size;
  float3 top = source.sample(smooth, left_spot).rgb * left_share.x
             + source.sample(smooth, float2(right_spot.x, left_spot.y)).rgb * right_share.x;
  float3 bottom = source.sample(smooth, float2(left_spot.x, right_spot.y)).rgb * left_share.x
                + source.sample(smooth, right_spot).rgb * right_share.x;
  return top * left_share.y + bottom * right_share.y;
}

/* Mix in the veil until the color reaches the luminance limit. Then ink has its contrast. */
static float3 guard_luma(float3 color, float3 veil, float limit, float is_night) {
  float luma = measure_luma(color);
  float gap = is_night > 0.5 ? luma - limit : limit - luma;
  if (gap <= 0.0) return color;
  float room = abs(measure_luma(veil) - luma);
  return mix(color, veil, saturate(gap / max(room, 1e-4)));
}

/* Linear light to screen color, with a soft shoulder and a small dither: interleaved gradient noise (Jorge Jimenez, SIGGRAPH 2014). */
static float3 encode_screen(float3 color, float2 pixel) {
  float3 soft = color / (1.0 + max(color - 0.85, 0.0) * 0.9);
  float3 low = soft * 12.92;
  float3 high = 1.055 * pow(max(soft, 0.0), float3(1.0 / 2.4)) - 0.055;
  float grain = fract(52.9829189 * fract(dot(pixel, float2(0.06711056, 0.00583715)))) - 0.5;
  return select(high, low, soft < 0.0031308) + grain / 255.0;
}

/* ---- eddies: they turn the film ---- */

constant int EDDY_COUNT = 6;
constant float EDDY_RATE = 0.025;  /* lives in one second of the film */
constant float EDDY_TURN = 2.5;    /* radians in the middle */
constant float2 GOAL_STEP = float2(0.7548777, 0.5698403);  /* the R2 sequence */

/* Way of one eddy: from the burst through a point of the picture. Its steps spread these points evenly. */
static float2 aim_eddy(float number, constant FilmFrame &frame) {
  float2 goal = fract(number * GOAL_STEP + 0.5) * frame.size - frame.burst;
  return goal / max(length(goal), 1.0);
}

/*
 * Eddies leave the burst one after the other. Each one turns the film around its middle, grows,
 * and goes out of the picture. It starts and ends without a turn, so nobody sees it jump back.
 */
static float2 stir_point(float2 point, constant FilmFrame &frame) {
  for (int index = 0; index < EDDY_COUNT; index++) {
    float age = frame.time_s * EDDY_RATE + float(index) / float(EDDY_COUNT);
    float life = fract(age);
    float2 way = aim_eddy(floor(age) * float(EDDY_COUNT) + float(index), frame);
    float2 local = point - way * mix(0.10, 1.45, life);
    float room = 0.10 + 0.34 * life;
    float grip = smoothstep(0.0, 0.25, life) * (1.0 - smoothstep(0.80, 1.0, life));
    float side = index % 2 == 0 ? 1.0 : -1.0;
    float turn = side * EDDY_TURN * grip * exp(-dot(local, local) / (room * room));
    point += float2x2(float2(cos(turn), sin(turn)), float2(-sin(turn), cos(turn))) * local - local;
  }
  return point;
}

/* The film flows, so no crease stays straight. */
static float2 bend_point(float2 flat_point, constant FilmFrame &frame) {
  float2 point = stir_point(flat_point, frame);
  float grip = smoothstep(0.03, 0.55, length(point));
  float3 slow = float3(point * 1.9, frame.time_s * 0.020);
  float3 fine = float3(point * 7.0, frame.time_s * 0.035);
  float2 wide = float2(noise_solid(slow), noise_solid(slow + 19.7)) - 0.5;
  float2 tight = float2(noise_solid(fine), noise_solid(fine + 7.3)) - 0.5;
  return point + (wide * 0.34 + tight * 0.045) * grip;
}

/* ---- creases: lines that leave the burst, with sheets of film between them ---- */

constant int CREASE_COUNT = 7;

/* Direction and bend in radians, then the start point. */
constant float4 CREASES[CREASE_COUNT] = {
  float4(1.36, -0.10, 0.045, 0.055),
  float4(2.30, -0.12, -0.005, 0.030),
  float4(2.62, 0.04, -0.045, 0.010),
  float4(3.18, 0.06, -0.030, -0.010),
  float4(4.02, 0.95, -0.020, -0.030),
  float4(5.48, 0.12, 0.000, -0.020),
  float4(5.97, -0.22, 0.030, 0.030),
};

struct Crease {
  float turn;    /* angle to the crease, in radians */
  float side;    /* distance to the crease, with a sign for the side */
  float reach;   /* distance to its start */
};

static float wrap_angle(float angle) {
  return (fract(angle / (2.0 * M_PI_F) + 0.5) - 0.5) * 2.0 * M_PI_F;
}

static Crease find_crease(int index, float2 point) {
  float4 shape = CREASES[index];
  float2 local = point - shape.zw;
  float reach = length(local);
  float turn = wrap_angle(atan2(local.y, local.x) - shape.x - shape.y * reach);
  float side = cos(turn) > 0.0 ? reach * sin(turn) : sign(turn) * reach;
  return Crease{turn, side, reach};
}

/* ---- first pass: sheets, folds, clouds and ripples ---- */

/* How far a noise position moves from one pixel to the next. */
static float measure_step(float3 point) {
  float3 change = fwidth(point);
  return max(change.x, max(change.y, change.z));
}

/* Four octaves of noise. An eddy can press them together, and one that is too fine for this image fades. */
static float sum_noise(float3 point, float fineness) {
  float total = 0.0;
  float share = 0.5;
  for (int octave = 0; octave < 4; octave++) {
    float haze = smoothstep(0.30, 0.75, fineness);
    total += share * mix(noise_solid(point), 0.5, haze);
    point = point * 2.03 + 7.1;
    fineness *= 2.03;
    share *= 0.5;
  }
  return total / 0.9375;
}

static float3 pick_sheet(int index, float far, constant FilmFrame &frame) {
  float3 rose = mix(frame.mauve, frame.peach, 0.45);
  float3 near_tones[CREASE_COUNT] = {rose, frame.pearl, frame.mauve, frame.mauve, frame.teal, frame.peach, frame.mauve};
  float3 far_tones[CREASE_COUNT] = {frame.mauve, rose, frame.mauve, frame.teal, frame.teal, frame.pearl, frame.teal};
  return mix(near_tones[index], far_tones[index], far);
}

/* Each sheet of film fills the angle between two creases. */
static float3 fill_sheets(float2 point, float drift, constant FilmFrame &frame) {
  Crease creases[CREASE_COUNT];
  for (int index = 0; index < CREASE_COUNT; index++) creases[index] = find_crease(index, point);
  float3 color = float3(0.0);
  float total = 1e-3;
  for (int index = 0; index < CREASE_COUNT; index++) {
    Crease here = creases[index];
    Crease next = creases[(index + 1) % CREASE_COUNT];
    float edge = 0.010 / max(here.reach, 0.02) + 0.02;
    float share = smoothstep(-edge, edge, here.turn) * smoothstep(-0.30, 0.30, -next.turn);
    color += share * pick_sheet(index, smoothstep(0.05, 0.65, here.reach + drift * 0.6), frame);
    total += share;
  }
  return color / total;
}

/* A noise position that is long in the direction of the flow, so that patches become streaks. */
static float3 stretch_point(float2 point, float turns, float width, float time_s) {
  float reach = length(point);
  float2 ray = point / max(reach, 1e-4);
  return float3(ray * turns + point * width, reach * 0.9 - time_s * 0.030);
}

/* Silk folds that run along the flow. */
static float shade_folds(float2 point, float time_s) {
  float2 ray = point / max(length(point), 1e-4);
  float3 seed = stretch_point(point, 2.3, 1.4, time_s);
  float fineness = measure_step(seed);
  float here = sum_noise(seed, fineness);
  float beside = sum_noise(seed + float3(float2(-ray.y, ray.x) * 0.16 + point * 0.02, 0.05), fineness);
  return clamp((here - beside) * 5.0, -1.0, 1.0);
}

/* Long ripples, as on slow water: dark troughs and warm tops. */
static float3 add_ripples(float3 body, float2 point, constant FilmFrame &frame) {
  float2 along = float2(-0.83, 0.56);
  float3 seed = float3(dot(point, along) * 1.9, dot(point, float2(-along.y, along.x)) * 17.0, frame.time_s * 0.03);
  float fineness = measure_step(seed);
  float mask = smoothstep(-0.02, 0.22, -point.y) * smoothstep(-0.02, 0.30, -point.x);
  if (mask < 0.01) return body;
  float height = sum_noise(seed, fineness);
  float top = smoothstep(0.52, 0.74, height) * smoothstep(0.30, 0.65, noise_solid(float3(point * 5.0, 2.0)));
  body *= 1.0 + mask * (height - 0.5) * 0.9;
  return mix(body, frame.peach, top * mask * 0.50);
}

fragment float4 paint_sheets(Pixel pixel [[stage_in]],
                             constant FilmFrame &frame [[buffer(0)]],
                             constant float3 *spectrum [[buffer(1)]]) {
  float2 point = bend_point((pixel.place - frame.burst) / frame.unit, frame);
  float reach = length(point);
  float3 drift_seed = float3(point * 1.7, frame.time_s * 0.02 + 4.0);
  float drift = sum_noise(drift_seed, measure_step(drift_seed)) - 0.5;
  float3 cloud_seed = float3(point * 2.6 + drift * 1.4, frame.time_s * 0.02 + 14.0);
  float cloud = sum_noise(cloud_seed, measure_step(cloud_seed));
  float3 veil_seed = stretch_point(point, 1.7, 1.3, frame.time_s) + 31.0;
  float veil = sum_noise(veil_seed, measure_step(veil_seed));

  float3 body = fill_sheets(point, drift, frame);
  body *= 1.0 + 0.40 * shade_folds(point, frame.time_s) + 0.55 * drift;
  float3 warm = mix(frame.peach, frame.gold * frame.shade, 0.35);
  body = mix(body, warm, 0.50 * smoothstep(0.50, 0.78, cloud) * exp(-reach * 1.6));
  float3 iris = read_pearl(spectrum, 1.0 - smoothstep(0.48, 0.64, veil)) * frame.shade;
  body = mix(body, iris, 0.36 * smoothstep(0.42, 0.70, veil) * exp(-reach * 1.4));
  return float4(add_ripples(body, point, frame), 1.0);
}

/* ---- second pass: rainbows, lines of light, bubbles and the burst ---- */

/* The color of the film, and the light on it. */
struct Look {
  float3 body;
  float3 light;
};

/* A crease has no back half, so a larger angle has no light. */
constant float FRONT_ANGLE = 1.5;

/* Ribbon width, ribbon light, line light, light length. */
constant float4 LAMPS[CREASE_COUNT] = {
  float4(0.040, 0.62, 0.62, 0.30),
  float4(0.030, 0.10, 0.42, 0.50),
  float4(0.060, 0.08, 0.00, 0.20),
  float4(0.040, 0.05, 0.00, 0.20),
  float4(0.070, 0.26, 0.40, 0.26),
  float4(0.050, 0.05, 0.05, 0.40),
  float4(0.055, 0.20, 0.30, 0.50),
};

/* Rainbow width, strength, side of the crease, start distance. */
constant float4 BANDS[CREASE_COUNT] = {
  float4(0.040, 0.35, -1.0, 0.20),
  float4(0.045, 0.45, 1.0, 0.18),
  float4(0.230, 1.00, -1.0, 0.12),
  float4(0.050, 0.00, 1.0, 0.30),
  float4(0.130, 0.90, 1.0, 0.14),
  float4(0.110, 0.75, 1.0, 0.04),
  float4(0.050, 0.25, 1.0, 0.20),
};

/* How much each crease carries bubbles, and how far they go. */
constant float2 FOAMS[CREASE_COUNT] = {
  float2(0.55, 0.16), float2(0.30, 0.14), float2(0.10, 0.10), float2(0.80, 0.48),
  float2(1.10, 0.34), float2(0.30, 0.12), float2(1.10, 0.42),
};

/* Farther from the crease than this there is no color and no light. */
static float find_limit(int index, float reach) {
  float rainbow = BANDS[index].x * (0.30 + min(reach, 0.55)) * 1.82;
  float ribbon = LAMPS[index].x * (0.45 + 0.9 * exp(-reach * 6.0)) * 1.9;
  return max(rainbow, ribbon);
}

/* Path difference across a rainbow: coral, gold, a short green, then a wide aqua. */
static float pick_path(float span) {
  return 1000.0 - 95.0 * smoothstep(0.0, 0.30, span)
                - 185.0 * smoothstep(0.20, 0.50, span)
                - 110.0 * smoothstep(0.55, 1.05, span);
}

/* Rainbow: coral at the crease, aqua away from it. */
static float3 paint_rainbow(float3 body, int index, Crease crease, float gleam,
                            constant FilmFrame &frame, constant float3 *spectrum) {
  float4 band = BANDS[index];
  float width = band.x * (0.30 + min(crease.reach, 0.55)) * (0.75 + 0.5 * gleam);
  float span = crease.side * band.z / width;
  bool is_outside = span < -0.30 || span > 1.45;
  if (is_outside || crease.reach < band.w) return body;
  float comb = noise_solid(float3(crease.reach * 105.0 + crease.side * 60.0, crease.side * 9.0, float(index) * 3.1));
  float shown = span + (comb - 0.5) * 0.06 + (gleam - 0.5) * 0.20;
  float cover = smoothstep(-0.12, 0.20, shown) * (1.0 - smoothstep(0.40, 1.30, shown));
  float rise = smoothstep(band.w, band.w + 0.22, crease.reach) * exp(-crease.reach * 0.9);
  float strength = cover * band.y * rise * (0.45 + 0.75 * gleam) * (1.0 - 0.75 * frame.calm);
  float3 rainbow = read_spectrum(spectrum, pick_path(shown)) * (0.72 + 0.46 * comb) * frame.shade;
  return mix(body, mix(rainbow, frame.pearl, 0.25), clamp(strength, 0.0, 0.88));
}

/* A ribbon of light, with threads, that ends in one line. */
static float3 light_ribbon(int index, Crease crease, float gleam, constant FilmFrame &frame) {
  float4 lamp = LAMPS[index];
  float room = lamp.x * (0.45 + 0.9 * exp(-crease.reach * 6.0));
  float across = crease.side / room;
  if (abs(across) > 1.9) return float3(0.0);
  float strand = noise_solid(float3(across * 5.0 + 3.0, crease.reach * 2.2 - frame.time_s * 0.05, float(index) * 3.1));
  float ribbon = exp(-across * across * 2.0) * (0.35 + 1.1 * smoothstep(0.35, 0.8, strand));
  float fade = exp(-crease.reach / lamp.w) * smoothstep(0.0, 0.05, crease.reach);
  float line = exp(-abs(crease.side) / (0.0022 + 0.0020 * crease.reach)) * exp(-crease.reach / (lamp.w * 1.8));
  float3 light = frame.gold * ribbon * lamp.y * fade * (0.45 + 1.1 * frame.warmth);
  light += mix(frame.gold, float3(1.0), 0.25) * line * lamp.z * (0.15 + 1.5 * gleam * gleam);
  return light * (1.0 - 0.85 * frame.calm);
}

/* Bubbles sit on the creases, in patches. */
static float measure_foam(int index, Crease crease, constant FilmFrame &frame) {
  float2 foam = FOAMS[index];
  float width = 0.024 + 0.040 * exp(-crease.reach * 6.0);
  bool is_bare = abs(crease.side) > width * 2.2 || crease.reach > foam.y * 1.7;
  if (is_bare) return 0.0;
  float patches = smoothstep(0.35, 0.65, noise_solid(float3(crease.reach * 9.0, float(index) * 5.0, 1.0)));
  float along = exp(-pow(crease.reach / foam.y, 3.0)) * mix(patches, 1.0, exp(-crease.reach * 7.0));
  float across = exp(-pow(crease.side / width, 2.0));
  return foam.x * across * along * 2.0 * frame.bubbles * (1.0 - frame.calm);
}

/* How the film moves at one point. */
struct Flow {
  float2x2 back;   /* leads from the film to the picture, so that a bubble stays round */
  float stretch;   /* 1 is a film at rest */
};

static Flow measure_flow(float2 point, float2 flat_point) {
  float2 change_x = dfdx(point) / dfdx(flat_point.x);
  float2 change_y = dfdy(point) / dfdy(flat_point.y);
  float turn = change_x.x * change_y.y - change_y.x * change_x.y;
  float area = max(abs(turn), 1e-3);
  float spread = max(0.5 * (dot(change_x, change_x) + dot(change_y, change_y)) / area, 1.0);
  float2x2 back = float2x2(float2(change_y.y, -change_x.y), float2(-change_y.x, change_x.x)) * (sign(turn) / area);
  return Flow{back, sqrt(spread + sqrt(spread * spread - 1.0))};
}

/* The light that gives a bubble its edge and its glint. */
struct Sun {
  float2 way;      /* direction to the burst */
  float heat;      /* 1 turns rose bubbles to gold */
};

/* One layer of bubbles. quantity is 0 to 1. */
static Look blow_bubbles(Look look, Flow flow, float2 point, float size, float quantity, Sun sun, constant FilmFrame &frame) {
  float2 cell = floor(point / size);
  for (int turn = 0; turn < 9; turn++) {
    float2 near = cell + float2(turn % 3 - 1, turn / 3 - 1);
    float2 jitter = hash_pair(near);
    float chance = hash_cell(near + 41.0);
    float grown = smoothstep(chance, chance + 0.25, quantity * 1.25) / flow.stretch;
    float room = size * mix(0.30, 0.62, jitter.x * jitter.y + 0.2) * grown;
    float2 local = flow.back * (point - (near + 0.5 + (jitter - 0.5) * 0.7) * size) / max(room, 1e-5);
    float ring = length(local);
    if (ring > 1.05) continue;
    float inside = (1.0 - smoothstep(0.92, 1.05, ring)) * step(1e-4, room);
    float edge = inside * smoothstep(0.62, 0.98, ring);
    float face = dot(local / max(ring, 1e-3), sun.way);
    float2 spot = local - sun.way * 0.42;
    float glint = exp(-dot(spot, spot) * 22.0) * inside;
    float back = pow(max(-face, 0.0), 2.0);
    look.body *= 1.0 - edge * 0.38 * (0.5 - 0.5 * face);
    look.body = mix(look.body, frame.ember * frame.shade, edge * smoothstep(-0.2, 0.9, face) * 0.55);
    look.light += (edge * back * 0.35 + glint * (0.35 + chance)) * mix(frame.ember, frame.gold, sun.heat) * (0.35 + sun.heat * 3.0);
  }
  return look;
}

/* Three sizes of bubbles. Near the burst they turn to gold. */
static Look add_foam(Look look, float2 point, float2 flat_point, float foam, constant FilmFrame &frame) {
  Flow flow = measure_flow(point, flat_point);
  if (foam < 0.02) return look;
  Sun sun = Sun{normalize(-flat_point + 1e-4), exp(-length(point) * 7.0)};
  look = blow_bubbles(look, flow, point, 0.034, foam * 0.85 * (1.0 - sun.heat), sun, frame);
  look = blow_bubbles(look, flow, point + 3.0, 0.019, foam, sun, frame);
  return blow_bubbles(look, flow, point + 6.0, 0.011, foam * (0.5 + sun.heat), sun, frame);
}

/* A rough edge for the burst. Far from the burst nobody can see it. */
static float2 tear_point(float2 flat_point, float time_s) {
  if (length(flat_point) > 0.25) return flat_point;
  float3 seed = float3(flat_point * 55.0, time_s * 0.2);
  return flat_point + (float2(noise_solid(seed), noise_solid(seed + 9.0)) - 0.5) * 0.022;
}

/* The burst is a short slanted streak, not a disc. */
static float3 light_burst(float2 flat_point, constant FilmFrame &frame) {
  float2 torn = tear_point(flat_point, frame.time_s);
  float2 streak = float2(dot(torn, float2(0.50, 0.866)), dot(torn, float2(-0.866, 0.50)));
  float2 narrow = streak * float2(24.0, 70.0);
  float core = exp(-dot(narrow, narrow));
  float halo = exp(-length(streak * float2(0.80, 1.30)) * mix(11.0, 6.5, frame.warmth));
  float3 white_gold = mix(frame.gold, float3(1.0), 0.4);
  float3 glow = frame.ember * halo * (0.30 + 0.50 * frame.warmth) * (1.0 - 0.6 * frame.calm);
  return glow + white_gold * core * 2.2 * (1.0 - frame.calm);
}

fragment float4 paint_film(Pixel pixel [[stage_in]],
                           constant FilmFrame &frame [[buffer(0)]],
                           constant float3 *spectrum [[buffer(1)]],
                           texture2d<float> sheets [[texture(0)]]) {
  float2 flat_point = (pixel.place - frame.burst) / frame.unit;
  float2 point = bend_point(flat_point, frame);
  Look look = Look{sample_cubic(sheets, pixel.place / frame.size), float3(0.0)};
  float foam = 0.0;
  for (int index = 0; index < CREASE_COUNT; index++) {
    Crease crease = find_crease(index, point);
    if (abs(crease.turn) > FRONT_ANGLE) continue;
    foam = max(foam, measure_foam(index, crease, frame));
    if (abs(crease.side) > find_limit(index, crease.reach)) continue;
    float gleam = noise_solid(float3(crease.reach * 7.0 - frame.time_s * 0.12, float(index) * 3.1, frame.time_s * 0.05));
    look.body = paint_rainbow(look.body, index, crease, gleam, frame, spectrum);
    look.light += light_ribbon(index, crease, gleam, frame);
  }
  look = add_foam(look, point, flat_point, min(foam, 1.3), frame);
  look.light += light_burst(flat_point, frame);

  float3 shown = look.body + look.light * frame.lamp;
  float glare = frame.is_night * frame.glare * exp(-length(point) * 5.0);
  float3 legible = guard_luma(shown, frame.veil, frame.limit + glare, frame.is_night);
  return float4(encode_screen(legible, pixel.corner.xy), 1.0);
}
