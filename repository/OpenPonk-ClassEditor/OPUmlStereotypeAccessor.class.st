"
Pluggable Magritte accessor identifying the applied stereotype property so form bindings can delegate stereotype changes to a dedicated undoable command.
"
Class {
	#name : 'OPUmlStereotypeAccessor',
	#superclass : 'MAPluggableAccessor',
	#category : 'OpenPonk-ClassEditor-Profiles',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Profiles'
}

{ #category : 'accessing' }
OPUmlStereotypeAccessor >> selector [

	^ #appliedStereotype
]
