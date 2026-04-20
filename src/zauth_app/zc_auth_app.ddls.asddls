@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'consumption view Admin Authorization'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.semanticKey: [ 'Userid' ]
@Metadata.allowExtensions: true
define root view entity ZC_AUTH_APP
  provider contract transactional_query

  as projection on ZI_AUTH_APP
{
      @ObjectModel.text.element: [ 'username' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #LOW
      @EndUserText.label: 'User id'
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'BusinessPartner'},
      distinctValues: true, useForValidation: true }]
      @Consumption.filter:{multipleSelections: false}
  key Userid,
      @ObjectModel.text.element: [ 'Apptext' ]
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_APPNAME', element: 'value_low'},
      additionalBinding: [{ localElement: 'Apptext', element: 'text', usage: #FILTER_AND_RESULT}],
      distinctValues: true, useForValidation: true }]
      @Consumption.filter:{multipleSelections: false}
  key Appname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'App text'
      Username,

      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_APPNAME', element: 'text'},
      additionalBinding: [{ localElement: 'Appname' , element: 'value_low', usage: #RESULT  }]}]
      Apptext,
      Createflag,
      Updateflag,
      Cancelflag,
      Readflag,
      Deleteflag,
      -- DYNAMIC VISIBILITY CONFIGURATION
      @UI.hidden: #(HideCancelFlag) -- Binds visibility to the virtual field
      discountflag,
      zlastchanged,
      zlcllastchanged,
      -- VIRTUAL ELEMENT DEFINITION
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AUTH_APP_CALC'
      HideCancelFlag
}
