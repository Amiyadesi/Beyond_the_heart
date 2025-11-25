extends Node

## 对话信号
signal dialog_start(id:String)
signal dialog_end(id:String)

## 对话变量
var current_npc:Npc
var current_stage:Node2D
