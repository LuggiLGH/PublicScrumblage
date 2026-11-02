shader_type canvas_item;

uniform sampler2D noise_tex : repeat_enable;
uniform sampler2D gradient_tex;

uniform vec4 brighter_color : source_color = vec4(1.0, 0.8, 0.0, 1.0);
uniform vec4 middle_color : source_color = vec4(1.0, 0.56, 0.0, 1.0);
uniform vec4 darker_color : source_color = vec4(0.64, 0.2, 0.05, 1.0);

uniform float spread : hint_range(0.0, 1.0) = 0.5;
uniform float speed : hint_range(0.0, 5.0) = 1.0;

void fragment()
{
	float noise_value = texture(
		noise_tex,
		UV + vec2(0.0, TIME * speed)
	).r;

	float gradient_value = texture(gradient_tex, UV.yx).r;

	gradient_value -= smoothstep(
		spread,
		spread + 0.5,
		length(UV - vec2(0.5)) / spread
	);

	float step1 = step(noise_value, gradient_value);
	float step2 = step(noise_value, gradient_value - 0.2);
	float step3 = step(noise_value, gradient_value - 0.4);

	vec3 bd_color = mix(
		brighter_color.rgb,
		darker_color.rgb,
		step1 - step2
	);

	vec4 color = vec4(bd_color, step1);

	color.rgb = mix(
		color.rgb,
		middle_color.rgb,
		step2 - step3
	);
	
	 vec4 texture_color = texture(TEXTURE, UV);
	
	COLOR = color * texture_color;
}