extends SceneTree
const Director = preload("res://scripts/raid_director.gd")
func _initialize() -> void:
	var d := Director.new()
	var checks: Array[bool] = []
	d.contract_index = 0
	checks.append(d.reward(2,200,5,true)==0)
	checks.append(d.reward(3,0,0,true)==75)
	checks.append(d.reward(3,0,0,false)==0)
	d.contract_index = 1
	checks.append(d.reward(3,149,3,true)==0)
	checks.append(d.reward(0,150,0,true)==100)
	d.contract_index = 2
	checks.append(d.reward(3,200,2,true)==0)
	checks.append(d.reward(0,0,3,true)==120)
	var random := RandomNumberGenerator.new()
	random.seed = 42
	d.reset(random)
	checks.append(d.schedule.size()==2 and d.schedule[0].kind!=d.schedule[1].kind)
	checks.append(d.due(0.0)=="")
	var first: float = d.schedule[0].time
	var kind := d.due(first)
	checks.append(not kind.is_empty())
	d.resolve(first,false)
	checks.append(d.due(first+9.0)=="")
	checks.append(d.due(first+10.0)==kind)
	d.resolve(first+10.0,true)
	checks.append(d.cursor==1)
	var second: float = d.schedule[1].time
	checks.append(d.due(second)!=kind)
	d.resolve(second,true)
	checks.append(d.due(999.0)=="")
	var failures := checks.count(false)
	print("Director checks: ",checks.size(),"; failures: ",failures)
	quit(0 if failures==0 else 1)
