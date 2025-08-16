extends Resource
class_name Blend_mode

var alpha : float = 1.0

func blend(bottom : Color, top : Color) -> Color:
	#if bottom.a == 0.0: return Color(top, top.a * alpha)
	var ans = bottom.lerp(top, alpha * top.a)
	ans.a = max(0.0, bottom.a + (1.0 - bottom.a) * alpha * top.a)
	return ans
