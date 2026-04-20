@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for IPD BED TRANSFER'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_BED_ITEM
  as projection on ZHIMS_I_IPD_POSTBILL_BED_ITEM
{
  key PatientId,
  key AdmId,
  key SlNo,
      @Search.defaultSearchElement: true
      @Consumption.valueHelpDefinition: [{entity: { name: 'yvh_bedid', element: 'Bedid' },
      additionalBinding: [{ localElement: 'Presentbed', element: 'Bedtype' , usage: #FILTER_AND_RESULT }]
      }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Presentbedid,
      Presentbed,
      @Consumption.valueHelpDefinition: [{entity: { name: 'yvh_bedid', element: 'Bedid' },
      additionalBinding: [{ localElement: 'Changablebed', element: 'Bedtype' , usage: #FILTER_AND_RESULT }],
       useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Changablebedid,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'YVH_BED_TYPE', element: 'text'}, useForValidation: true,
      distinctValues: true
         }]
      Changablebed,
      Preratetyp,
      Fromdt,
      Todt,
      Efftime,
      Noofdays,
      @Consumption.filter.defaultValue: 'INR'
      CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      Charge,
      @Semantics.amount.currencyCode: 'CukyField'
      Rate,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'YVH_CHARGEABLE_RATE_TYPE', element: 'text'}, useForValidation: true,
      distinctValues: true
         }]
      Chgblratetyp,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      _parent : redirected to parent ZHIMS_C_IPD_POSTBILL_BED
}
where
      Presentbedid is not initial
  and SlNo         <> '3301'
