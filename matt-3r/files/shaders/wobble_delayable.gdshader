// From https://godotshaders.com
// delay functionality added
shader_type canvas_item;

uniform float amplitude: hint_range(0.0, 1.0);
uniform float speed: hint_range(0.0, 2.0);
uniform float delay: hint_range(0.0, 20.0);
void vertex() {
	// Called for every vertex the material is visible on.
	float time = TIME * (30. * speed);
	float wobbling = sin(time-delay) * 40. * amplitude;
	float direction = sin((time-delay) / 2.);
	VERTEX += vec2(direction * wobbling,wobbling);
	//VERTEX += direction;
}