shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// UNA NOCHE · «disco» · LA CAMPANA DEL SUELO.
//
// La campana mayor vista desde abajo, pintada con luz en el suelo delante de las
// palas: tres aros concéntricos y el badajo en el centro. No es un objeto: suma
// luz y no escribe profundidad, así que la bola, las palas y lo que haya encima
// lo tapan. Lo mueve `disco.gd`; aquí no hay reloj propio (ni TIME), solo los
// números que le pasa, para que dos capturas del mismo estado salgan iguales.
//
//   VACÍA      el dibujo en bronce apagado (aros y badajo), para que se sepa
//              dónde está antes de cargarla.
//   CARGANDO   el oro avanza por los tres aros, de fuera adentro, cada uno en el
//              sentido de las agujas del reloj desde arriba, con una cabeza más
//              clara donde va llegando. Un destello en cada entrada a un raíl.
//   LLENA      los tres aros de oro, quietos.
//   ARMADA     más clara, late (el latido lo da `latido`) y le salen lenguas de
//              ascua por el borde.
//   AL SONAR   una onda propia sale del centro y se lleva el oro (`vacia`, de 0
//              a 1); detrás queda un rescoldo que se apaga (`rescoldo`).
//
// Sin bucles ni ruido por código: el ruido es la textura de manchas de la casa.
// Ojo con `pow` de base negativa (NaN): los cuadrados van a mano.

uniform sampler2D tex_ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 bronce : source_color = vec3(0.54, 0.40, 0.14);
uniform vec3 oro : source_color = vec3(0.88, 0.65, 0.24);
uniform vec3 oro_claro : source_color = vec3(0.97, 0.85, 0.42);
uniform vec3 ascua : source_color = vec3(0.91, 0.51, 0.29);
// 0..1: la carga que se ve (ya suavizada).
uniform float carga = 0.0;
// 0..1: cuánto está armada (entra y sale en unas décimas).
uniform float armada = 0.0;
// 0..1: el latido de armada (0,5 + 0,5·sen).
uniform float latido = 0.0;
// 0..1: el destello de una entrada a un raíl.
uniform float destello = 0.0;
// 0..1: por dónde va la onda que vacía el disco al sonar; < 0, no hay onda.
uniform float vacia = -1.0;
// 0..1: el rescoldo del centro mientras suena.
uniform float rescoldo = 0.0;
// s: solo para mover el ruido de las lenguas y del rescoldo.
uniform float reloj = 0.0;
// Lo que deshace la sala oscurecida (1/exposición) por lo que luce la noche.
uniform float luz = 1.0;
// Los brillos de cada cosa (los pone `disco.gd`, son de tacto).
uniform float brillo_dibujo = 0.40;
uniform float brillo_relleno = 0.75;
uniform float brillo_armada = 1.6;
uniform float brillo_lenguas = 1.3;
uniform float brillo_onda = 1.8;
uniform float brillo_rescoldo = 0.9;

// El borde del disco está en r = 1; el plano llega a 1,25 para las lenguas.
const float MARGEN = 1.25;

float aro(float r, float radio, float ancho) {
	float d = (r - radio) / ancho;
	return exp(-d * d);
}

float banda(float r, float r0, float r1) {
	return smoothstep(r0 - 0.012, r0 + 0.012, r) * (1.0 - smoothstep(r1 - 0.012, r1 + 0.012, r));
}

// Lo encendido de un aro que se llena por ángulo (f de 0 a 1).
float barre(float ang, float f) {
	float s = 1.0 - smoothstep(f - 0.015, f, ang);
	return max(s * step(0.001, f), step(0.999, f));
}

// La cabeza clara del oro que avanza.
float cabeza(float ang, float f) {
	float d = (ang - f) / 0.025;
	return exp(-d * d) * step(0.001, f) * step(f, 0.999);
}

void fragment() {
	vec2 q = (UV * 2.0 - 1.0) * MARGEN;
	float r = length(q);
	// 0 arriba (hacia el fondo de la mesa) y creciendo en el sentido del reloj,
	// visto desde las palas.
	float ang = fract(atan(q.x, -q.y) / 6.2831853 + 1.0);
	float gasto = texture(tex_ruido, UV * 1.7).r;

	// EL DIBUJO: el canto, dos aros y el badajo, en bronce gastado.
	float dib = aro(r, 0.975, 0.030) + 0.75 * aro(r, 0.72, 0.018) + 0.75 * aro(r, 0.47, 0.018)
		+ 0.8 * aro(r, 0.19, 0.022);
	dib += 1.0 - smoothstep(0.075, 0.115, r);
	dib *= 0.7 + 0.6 * gasto;
	float dentro = 1.0 - smoothstep(0.95, 1.0, r);

	// EL ORO, por aros: el de fuera primero.
	float c3 = clamp(carga, 0.0, 1.0) * 3.0;
	float f0 = clamp(c3, 0.0, 1.0);
	float f1 = clamp(c3 - 1.0, 0.0, 1.0);
	float f2 = clamp(c3 - 2.0, 0.0, 1.0);
	float b0 = banda(r, 0.72, 0.975);
	float b1 = banda(r, 0.47, 0.72);
	float b2 = banda(r, 0.19, 0.47);
	float relleno = b0 * barre(ang, f0) + b1 * barre(ang, f1) + b2 * barre(ang, f2);
	float punta = b0 * cabeza(ang, f0) + b1 * cabeza(ang, f1) + b2 * cabeza(ang, f2);
	float llena = step(0.999, carga);

	float a = clamp(armada, 0.0, 1.0);
	float pulso = mix(1.0, 0.65 + 0.7 * latido, a);
	vec3 c_oro = mix(oro, oro_claro, a);

	vec3 col = bronce * (dib * brillo_dibujo + dentro * 0.08);
	col += c_oro * relleno * brillo_relleno * (0.8 + 0.3 * gasto) * mix(1.0, brillo_armada, a) * pulso;
	col += oro * dib * brillo_dibujo * (1.2 * clamp(carga, 0.0, 1.0) + 1.0 * llena) * pulso;
	col += oro_claro * punta * 1.1;

	// ARMADA: el disco entero respira y el borde echa lenguas.
	col += oro * dentro * (1.0 - r * 0.5) * a * 0.30 * pulso;
	float n = texture(tex_ruido, vec2(ang * 4.0, r * 0.5 - reloj * 0.45)).r;
	float alto = 0.05 + 0.22 * n * (0.55 + 0.45 * latido);
	float lengua = (1.0 - smoothstep(0.975, 0.975 + alto, r)) * smoothstep(0.90, 0.975, r);
	col += mix(ascua, oro_claro, 0.3) * lengua * a * brillo_lenguas;

	// EL DESTELLO de cada entrada.
	col += oro_claro * destello * (relleno * 0.9 + dib * 0.5 + dentro * 0.12);

	// AL SONAR: la onda sale del centro y se lleva el oro que queda fuera de ella.
	float hay = step(0.0, vacia);
	float v = clamp(vacia, 0.0, 1.0);
	float w = v * MARGEN;
	float frente = aro(r, w, 0.05 + 0.08 * v) * (1.0 - v) * hay;
	float queda = smoothstep(w - 0.05, w + 0.05, r) * (b0 + b1 + b2) * (1.0 - v) * hay;
	col += oro_claro * frente * brillo_onda + oro_claro * queda * brillo_relleno * brillo_armada * 0.8;

	// EL RESCOLDO del centro, mientras suena.
	float nr = texture(tex_ruido, UV * 2.3 + vec2(reloj * 0.04, -reloj * 0.07)).r;
	col += ascua * rescoldo * (1.0 - smoothstep(0.0, 0.45, r)) * (0.5 + 0.9 * nr) * brillo_rescoldo;

	ALBEDO = col * luz;
}
