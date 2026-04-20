@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for Relationship'
@UI.headerInfo:{
    typeName: 'Relative',
    typeNamePlural: 'Relatives',
    description:{
        label: 'Manage Relationship Table',
        type: #STANDARD
    }
 }
define root view entity ZVH_RELATIONSHIP
  as select from zrelatsh

{
      @UI.facet: [{ position: 10, label: 'Relationship Table', purpose: #STANDARD, type: #FIELDGROUP_REFERENCE, targetQualifier: 'genID'}]
      @UI: { identification: [{ position: 10 }],
             lineItem: [{ position: 10, label: 'Relative' }],
             selectionField: [{ position: 10 }],
             fieldGroup: [{ position: 10, label: 'Relationship with Patient', qualifier: 'genID' }]
              }
      @EndUserText.label: 'Relationship with Patient'
  key zrelatsh as Zrelatsh

}
