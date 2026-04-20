@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View Admin Authorization App'
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'Userid' ]
@Search.searchable: true
define root view entity ZI_AUTH_APP
  as select from zauth_admin_tab

{
      @ObjectModel.text.element: [ 'username' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #LOW
      @EndUserText.label: 'User id'
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'BusinessPartner'},
      distinctValues: true, useForValidation: true }]
      @Consumption.filter:{multipleSelections: false}
  key userid     as Userid,
      @ObjectModel.text.element: [ 'Apptext' ]
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_APPNAME', element: 'value_low'},
      additionalBinding: [{ localElement: 'Apptext', element: 'text', usage: #FILTER_AND_RESULT}],
      distinctValues: true, useForValidation: true }]
      @Consumption.filter:{multipleSelections: false}
  key appname    as Appname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'App text'
      username   as Username,

      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_APPNAME', element: 'text'},
      additionalBinding: [{ localElement: 'Appname' , element: 'value_low', usage: #RESULT  }]}]
      apptext    as Apptext,
      createflag as Createflag,
      updateflag as Updateflag,
      cancelflag as Cancelflag,
      readflag   as Readflag,
      deleteflag as Deleteflag,
      discountflag,

      zlastchanged,
      zlcllastchanged,
      /* In ZI_AUTH_APP Select List */
      case
        when appname = 'OPDBILL'
        or appname = 'OPDBILL_SE'
        or appname = 'OPDBILL_CL'
        or appname = 'PHARMABILL'
        then cast( '' as abap_boolean )  -- Visible (Hidden = False)
        else cast( 'X' as abap_boolean ) -- Hidden  (Hidden = True)
      end        as HideCancelFlag

}
