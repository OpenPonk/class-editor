"
Controller coordinating a UML InterfaceRealization edge between an implementing classifier and its contract interface.
"
Class {
	#name : 'OPUmlInterfaceRealizationController',
	#superclass : 'OPUmlRelationshipController',
	#category : 'OpenPonk-ClassEditor-Controllers',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Controllers'
}

{ #category : 'construction' }
OPUmlInterfaceRealizationController class >> diagramElementClass [

	^ OPUmlInterfaceRealizationShape
]

{ #category : 'accessing' }
OPUmlInterfaceRealizationController class >> viewModelClass [

	^ OPUmlInterfaceRealizationViewModel
]

{ #category : 'construction' }
OPUmlInterfaceRealizationController >> createModelIn: aParentModel [
	"Ensure interface realization uses its implementing classifier as container even when diagram model is passed."

	| containerModel |
	containerModel := ((aParentModel isKindOf: OPUMLMetaElement) and: [ aParentModel oclIsKindOf: #BehavioredClassifier ])
		                  ifTrue: [ aParentModel ]
		                  ifFalse: [ self source ifNotNil: [ :activeSource | activeSource model ] ].
	^ super createModelIn: containerModel
]

{ #category : 'connecting' }
OPUmlInterfaceRealizationController >> parentModelInTarget: aTargetController [
	"Interface realization is structurally owned by its implementing classifier (source)."

	^ self source
		  ifNotNil: [ :activeSource | activeSource model ]
		  ifNil: [ self model ifNotNil: [ :activeModel | activeModel implementingClassifier ] ]
]
