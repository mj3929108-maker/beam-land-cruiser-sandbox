extends Node
## AI Narrative & Cutscene Director (Missions, Dialogue, Camera3D PathFollow)

var missions: Array = [
	{
		"id": "free_roam_test",
		"titleAr": "التجوال الحر في المدينة",
		"descriptionAr": "استكشف خريطة المدينة الواسعة واختبر أداء سيارة اللاندكروزر على الأسفلت والوعر.",
		"type": "main",
		"dialogueLines": [
			{
				"speakerAr": "المهندس",
				"textAr": "السيارة جاهزة في المرآب. اركب واختبر نظام التعليق والصلابة."
			}
		],
		"cameraWaypoints": [
			[
				0,
				5,
				10
			],
			[
				0,
				2,
				0
			]
		]
	},
	{
		"id": "offroad_challenge",
		"titleAr": "تحدي الكثبان الصخرية",
		"descriptionAr": "اصعد نحو الممر الجبلي واختبر قدرات الدفع الرباعي وعزم الدوران القوي.",
		"type": "side",
		"dialogueLines": [
			{
				"speakerAr": "المساعد",
				"textAr": "انتبه للطريق الجبلي، الصخور هنا قد تلحق الضرر بالمحور الأمامي."
			}
		],
		"cameraWaypoints": [
			[
				-4000,
				50,
				3500
			],
			[
				-4000,
				5,
				3500
			]
		]
	}
]
var active_mission_index: int = 0
var cutscene_playing: bool = false

@onready var path_follow: PathFollow3D = get_node_or_null("CutscenePath/CutsceneFollow")
@onready var cutscene_cam: Camera3D = get_node_or_null("CutscenePath/CutsceneFollow/CutsceneCamera")

func play_active_cutscene() -> void:
	if not path_follow or not cutscene_cam:
		return
	cutscene_playing = true
	cutscene_cam.make_current()
	var tween := create_tween()
	tween.tween_property(path_follow, "progress_ratio", 1.0, 6.0)
	tween.tween_callback(func(): cutscene_playing = false)

func get_current_mission() -> Dictionary:
	if missions.is_empty():
		return {}
	return missions[mini(active_mission_index, missions.size() - 1)]
