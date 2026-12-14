"
Controller coordinating a UML Interface diagram shape and its ViewModel, including attribute, operation, generalization, realization, and association connections.
"
Class {
	#name : 'OPUmlInterfaceController',
	#superclass : 'OPUmlClassifierController',
	#category : 'OpenPonk-ClassEditor-Controllers',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Controllers'
}

{ #category : 'construction' }
OPUmlInterfaceController class >> diagramElementClass [

	^ OPUmlInterfaceShape
]

{ #category : 'accessing' }
OPUmlInterfaceController class >> viewModelClass [

	^ OPUmlInterfaceViewModel
]

{ #category : 'connecting' }
OPUmlInterfaceController >> canBeSourceFor: aController [

	^ (aController isKindOf: OPUmlGeneralizationController) or: [ super canBeSourceFor: aController ]
]

{ #category : 'connecting' }
OPUmlInterfaceController >> canBeTargetFor: aController [

	^ (aController isKindOf: OPUmlAttributeController) or: [
			  (aController isKindOf: OPUmlOperationController) or: [
					  (aController isKindOf: OPUmlAssociationController) or: [
							  (aController isKindOf: OPUmlInterfaceRealizationController) or: [
									  (aController isKindOf: OPUmlGeneralizationController) and: [
										  aController source ~= self and: [ aController source isNil or: [ aController source isKindOf: self class ] ] ] ] ] ] ]
]

{ #category : 'figures' }
OPUmlInterfaceController >> createAdornmentsBy: builder [

	self
		createOperationAdornmentBy: builder;
		createAssociationAdornmentBy: builder;
		createGeneralizationAdornmentBy: builder
]

{ #category : 'figures' }
OPUmlInterfaceController >> createAssociationAdornmentBy: builder [

	builder addIconShape: OPUmlRoassalIconFactory directedAssociationAdornmentIcon action: [
			| tool |
			tool := OPConnectionCreationTool new
				        palette: self diagramController editor palette;
				        factory: [ OPUmlAssociationController new ].
			self diagramController editor palette selectTool: tool.
			tool selectedControllers: { self } ]
]

{ #category : 'figures' }
OPUmlInterfaceController >> createGeneralizationAdornmentBy: builder [

	builder addIconShape: OPUmlRoassalIconFactory generalizationAdornmentIcon action: [
			| tool |
			tool := OPConnectionCreationTool new
				        palette: self diagramController editor palette;
				        factory: [ OPUmlGeneralizationController new ].
			self diagramController editor palette selectTool: tool.
			tool selectedControllers: { self } ]
]

{ #category : 'figures' }
OPUmlInterfaceController >> createOperationAdornmentBy: builder [

	builder addIconShape: OPUmlRoassalIconFactory operationAdornmentIcon action: [
			| creationToolInstance |
			creationToolInstance := OPNodeCreationTool new
				                        palette: self diagramController editor palette;
				                        factory: [ OPUmlOperationController new ].
			self diagramController editor palette selectTool: creationToolInstance.
			creationToolInstance whenCreated: [ :operationController |
					operationController modelChanged.
					operationController diagramController ifNotNil: [ :owningDiagramController |
						owningDiagramController form ifNotNil: [ :form | form focusFirstInput ] ] ].
			creationToolInstance selectedControllers: { self } ]
]
