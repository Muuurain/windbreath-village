shader_type canvas_item;

uniform float flow_speed : hint_range(0.1, 3.0) = 0.65;
uniform float strength : hint_range(0.0, 0.35) = 0.14;
uniform vec4 highlight_color : source_color = vec4(0.90, 0.98, 1.0, 1.0);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float streak = sin((UV.x * 16.0 - UV.y * 10.0) - TIME * flow_speed * 2.4);
	float crest = cos((UV.x * 12.0 + UV.y * 18.0) + TIME * flow_speed * 1.3);
	float glint = smoothstep(0.62, 0.96, streak * crest) * strength;
	COLOR = vec4(mix(tex.rgb, highlight_color.rgb, glint * tex.a), tex.a) * COLOR;
}
