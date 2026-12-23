extends SceneTree

func _initialize() -> void:
	var session := TeacherTestSession.new()
	assert(session.requested_count == 15, "Default question count should be 15")
	assert(not session.set_question_count(0), "Zero questions must be rejected")
	assert(session.set_question_count(100), "100 questions must be accepted")
	assert(session.set_question_count(500), "500 questions must be accepted")

	var bank: Array[Dictionary] = []
	for index in range(500):
		bank.append({
			"id": "q-%d" % index,
			"question": "Question %d" % index,
			"correct_answer": index
		})
	var started := session.start(bank)
	assert(started.ok and started.question_count == 500, "A 500-question test should start")
	assert(session.submit_answer("q-0", 0), "Valid answer should be accepted")
	assert(session.submit_answer("q-499", 499), "Last question answer should be accepted")
	assert(not session.submit_answer("missing", 1), "Unknown question must be rejected")
	var result := session.finish()
	assert(result.total == 500, "Result should retain selected question count")
	assert(result.answered == 2, "Result should count submitted answers")
	assert(result.correct == 2, "Correct answers should be evaluated")
	assert(not session.active, "Finished test should become inactive")

	session.set_question_count(501)
	var insufficient := session.start(bank)
	assert(not insufficient.ok and insufficient.error == "not_enough_questions", "Insufficient bank must fail clearly")
	session.reset()
	print("PASS: configurable 100/500+ question counts, answers, scoring and insufficient-bank handling.")
	quit(0)
