#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

// Projette une photo équirectangulaire. Même calcul que PanoramaCamera (Dart).
uniform vec2 uSize;
uniform float uYaw;
uniform float uPitch;
uniform float uTan;
uniform sampler2D uImage;

out vec4 fragColor;

const float PI = 3.14159265359;

void main() {
  vec2 p = (FlutterFragCoord().xy / uSize * 2.0 - 1.0) * vec2(uSize.x / uSize.y, -1.0) * uTan;
  vec3 ray = normalize(vec3(p, 1.0));
  float y = ray.y * cos(uPitch) + ray.z * sin(uPitch);
  float z = ray.z * cos(uPitch) - ray.y * sin(uPitch);
  float x = ray.x * cos(uYaw) + z * sin(uYaw);
  z = z * cos(uYaw) - ray.x * sin(uYaw);
  vec2 uv = vec2(atan(x, z) / (2.0 * PI) + 0.5, 0.5 - asin(clamp(y, -1.0, 1.0)) / PI);
  fragColor = texture(uImage, uv);
}
