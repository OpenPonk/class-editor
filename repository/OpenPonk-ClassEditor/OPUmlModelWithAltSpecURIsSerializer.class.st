Class {
	#name : 'OPUmlModelWithAltSpecURIsSerializer',
	#superclass : 'OPUmlModelSerializer',
	#category : 'OpenPonk-ClassEditor-Persistence',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Persistence'
}

{ #category : 'accessing' }
OPUmlModelWithAltSpecURIsSerializer class >> exportVersion [

	^ 2
]

{ #category : 'accessing' }
OPUmlModelWithAltSpecURIsSerializer class >> maxImportVersion [

	^ 3
]

{ #category : 'accessing' }
OPUmlModelWithAltSpecURIsSerializer >> exportVersionForModel: aModel [

	| allElements |
	allElements := IdentitySet new.
	OPUmlCommonTypesFactory collectAllElementsFrom: aModel into: allElements.
	(allElements anySatisfy: [ :eachElement |
		 (eachElement isKindOf: OPUMLInterface) or: [ eachElement isKindOf: OPUMLInterfaceRealization ] ]) ifTrue: [ ^ 3 ].
	^ super exportVersionForModel: aModel
]
