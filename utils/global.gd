extends Node

var is_unlock:bool
var player:Player
var main:Main
var tip_book:TipBook
var camera:Camera2D

var current_stage_name:String = ""
var current_setting:Dictionary = {
			"BGM": 0.5, 
			"SFX": 0.5, 
			"SIZE": Vector2(1280,720), 
			"MODE": 1,
			"UMLOCK": false,
		}
