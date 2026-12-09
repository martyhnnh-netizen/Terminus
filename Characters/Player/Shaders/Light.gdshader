shader_type canvas_item;

// Atmosphere & Color Grading
uniform vec4 darkness_color : source_color = vec4(0.02, 0.03, 0.07, 0.94);
uniform vec4 beam_tint : source_color = vec4(1.0, 0.94, 0.82, 0.14);

// Wall Occlusion
uniform sampler2D shadow_mask_tex : hint_default_white;
uniform bool use_wall_occlusion = true;

uniform vec2 light_pos = vec2(0.5, 0.5);

// Constant Center Light
uniform float ambient_radius : hint_range(0.0, 1.0) = 0.08;
uniform float ambient_softness : hint_range(0.001, 0.5) = 0.06;

// Flashlight Cone & Toggle Power
uniform float flashlight_power : hint_range(0.0, 1.0) = 1.0;
uniform float battery_level : hint_range(0.0, 1.0) = 1.0;
uniform vec2 flashlight_dir = vec2(1.0, 0.0);
uniform float flashlight_length : hint_range(0.0, 1.5) = 0.45;
uniform float flashlight_softness : hint_range(0.001, 0.5) = 0.16;
uniform float cone_angle : hint_range(0.0, 3.14159) = 0.52;
uniform float cone_edge_softness : hint_range(0.001, 0.5) = 0.18;
uniform float cone_origin_offset : hint_range(0.0, 0.2) = 0.05;

// Realism: Hotspot, Breathing & Dust Motes
uniform float hotspot_strength : hint_range(0.0, 1.0) = 0.35;
uniform float hotspot_width_ratio : hint_range(0.1, 0.9) = 0.45;
uniform float flicker_speed : hint_range(0.0, 15.0) = 2.5;
uniform float flicker_intensity : hint_range(0.0, 0.1) = 0.015;
uniform float dust_intensity : hint_range(0.0, 0.4) = 0.12;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void fragment() {
	float aspect_ratio = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;

	// 1. Organic breathing + Low-Battery Dying Stutter
	float pulse = (sin(TIME * flicker_speed) * 0.65 + sin(TIME * flicker_speed * 3.7) * 0.35) * flicker_intensity;
	
	float effective_power = flashlight_power;
	if (battery_level < 0.25 && flashlight_power > 0.0) {
		float urgency = (0.25 - battery_level) * 4.0;
		float stutter = step(0.15 * urgency, hash(vec2(floor(TIME * 18.0), 1.0)));
		effective_power *= mix(1.0, stutter * 0.65 + 0.35, urgency);
	}

	// 2. Constant Center Light
	vec2 uv = SCREEN_UV - light_pos;
	uv.x *= aspect_ratio;
	float dist = length(uv);
	
	float current_ambient = ambient_radius + (pulse * 0.25);
	float ambient_mask = 1.0 - smoothstep(current_ambient - ambient_softness, current_ambient, dist);

	// 3. Flashlight Cone Setup
	vec2 aim_dir = normalize(vec2(flashlight_dir.x * aspect_ratio, flashlight_dir.y));
	vec2 cone_uv = uv + (aim_dir * cone_origin_offset);
	float cone_dist = length(cone_uv);
	vec2 pixel_dir = normalize(cone_uv);
	
	float angle_dot = dot(pixel_dir, aim_dir);
	float forward_fade = smoothstep(-0.02, 0.04, dot(uv, aim_dir));
	float current_length = (flashlight_length + cone_origin_offset + pulse) * mix(0.2, 1.0, effective_power);
	
	// Outer Spill
	float min_dot = cos(cone_angle);
	float max_dot = cos(max(0.0, cone_angle - cone_edge_softness));
	float outer_angle_mask = smoothstep(min_dot, max_dot, angle_dot);
	float outer_dist_mask = 1.0 - smoothstep(current_length - flashlight_softness, current_length, cone_dist);
	float outer_beam = outer_angle_mask * outer_dist_mask * forward_fade;
	
	// Inner Hotspot
	float hot_angle = cone_angle * hotspot_width_ratio;
	float hot_min_dot = cos(hot_angle);
	float hot_max_dot = cos(max(0.0, hot_angle - (cone_edge_softness * 0.6)));
	float hot_angle_mask = smoothstep(hot_min_dot, hot_max_dot, angle_dot);
	float hot_dist_mask = 1.0 - smoothstep((current_length * 0.85) - flashlight_softness, current_length * 0.85, cone_dist);
	float hotspot_beam = hot_angle_mask * hot_dist_mask * forward_fade;

	float flashlight_mask = clamp(outer_beam * (1.0 - hotspot_strength) + (hotspot_beam * hotspot_strength), 0.0, 1.0);
	flashlight_mask *= effective_power;

	// 4. Wall Occlusion Mask
	float wall_visibility = 1.0;
	if (use_wall_occlusion) {
		vec4 shadow_sample = texture(shadow_mask_tex, SCREEN_UV);
		float brightness = min(shadow_sample.r, min(shadow_sample.g, shadow_sample.b));
		wall_visibility = smoothstep(0.45, 0.55, brightness);
	}

	flashlight_mask *= wall_visibility;

	// 5. Drifting Dust Motes (strictly inside unoccluded beam)
	float dust1 = noise(uv * 225.0 + vec2(TIME * 0.18, -TIME * 0.12));
	float dust2 = noise(uv * 175.0 + vec2(-TIME * 0.14, TIME * 0.22));
	float dust_specks = smoothstep(0.68, 0.92, dust1 * dust2 * 2.2);
	float dust_boost = dust_specks * dust_intensity * flashlight_mask * wall_visibility;

	// 6. Combine Ambient + Flashlight + Dust & Apply Color Grading
	float total_light = clamp(max(ambient_mask, flashlight_mask) + dust_boost, 0.0, 1.0);
	
	float final_alpha = darkness_color.a * (1.0 - total_light);
	float tint_amount = clamp((flashlight_mask + dust_boost) * beam_tint.a, 0.0, 1.0);
	
	vec3 final_rgb = mix(darkness_color.rgb, beam_tint.rgb, tint_amount / max(final_alpha + tint_amount, 0.001));
	final_alpha = max(final_alpha, tint_amount * 0.65);

	COLOR = vec4(final_rgb, final_alpha);
}
