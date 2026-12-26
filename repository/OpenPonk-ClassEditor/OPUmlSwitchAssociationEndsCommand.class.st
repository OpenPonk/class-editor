"
Symmetric undoable command that swaps the source and target member ends of a UML association and notifies open diagram controllers and forms.
"
Class {
	#name : 'OPUmlSwitchAssociationEndsCommand',
	#superclass : 'OPCommand',
	#instVars : [
		'viewModel'
	],
	#category : 'OpenPonk-ClassEditor-Commands',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Commands'
}

{ #category : 'instance creation' }
OPUmlSwitchAssociationEndsCommand class >> viewModel: aViewModel [

	^ self new
		  viewModel: aViewModel;
		  yourself
]

{ #category : 'testing' }
OPUmlSwitchAssociationEndsCommand >> affectsRootModel: aRootModel [

	(viewModel isNotNil and: [ viewModel registry isNotNil ]) ifTrue: [ ^ viewModel modelRootViewModel model == aRootModel ].
	^ self affectsModel
]

{ #category : 'executing' }
OPUmlSwitchAssociationEndsCommand >> execute [

	viewModel switchSourceAndTarget
]

{ #category : 'executing' }
OPUmlSwitchAssociationEndsCommand >> undo [

	viewModel switchSourceAndTarget
]

{ #category : 'initialization' }
OPUmlSwitchAssociationEndsCommand >> viewModel: aViewModel [

	viewModel := aViewModel
]
