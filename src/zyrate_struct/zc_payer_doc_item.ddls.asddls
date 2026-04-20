@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection view for Doctor Payer rate'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_PAYER_DOC_ITEM
  as projection on ZI_PAYER_DOC_ITEM
{
  key    Payer,
  key    Uhid,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_EXT_HOS_DOC', element: 'DoctorType'},
         additionalBinding: [
                             { localElement: 'Docid', element: 'DoctorId', usage: #FILTER }],
         useForValidation: true}]
         @Consumption.filter:{multipleSelections: false, mandatory: true, selectionType: #SINGLE}
  key    Dept,
         @Search.defaultSearchElement: true
         @Search.fuzzinessThreshold: 0.7
         @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_EXT_HOS_DOC', element: 'DoctorId'},
         additionalBinding: [
                            { localElement: 'Dept', element: 'DoctorType', usage: #RESULT },
                            { localElement: 'Docname', element: 'DoctorName', usage: #FILTER_AND_RESULT }
         ],useForValidation: true}]
         @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
         @EndUserText.label:'Doctor Id'
         @ObjectModel.text.element: [ 'Docname' ]
  key    Docid,
         //    @Consumption.valueHelpDefinition: [{ entity:{name: 'ZVH_EXT_HOS_DOC', element: 'DoctorName'}}]
         //    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key    Slno,
         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_USR_LOCATION', element: 'value_low' },useForValidation: true}]
         @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
         location,
         Docname,
         Deptname,
         Subdivision,
         Matnr,
         Matdesc,
         Matgrp,
         @Consumption.valueHelpDefinition: [{ entity:{ name:'I_Currency' , element: 'Currency'}}]
         CukyField,
         @Semantics.amount.currencyCode: 'CukyField'
         Rate,
         @Semantics.amount.currencyCode: 'CukyField'
         Icurate,
         @Semantics.amount.currencyCode: 'CukyField'
         Exerate,
         @Semantics.amount.currencyCode: 'CukyField'
         Dourate,
         @Semantics.amount.currencyCode: 'CukyField'
         Sinrate,
         @Semantics.amount.currencyCode: 'CukyField'
         Suirate,
         @Semantics.amount.currencyCode: 'CukyField'
         Isorate,
         @Semantics.amount.currencyCode: 'CukyField'
         Outrate,
         @Semantics.amount.currencyCode: 'CukyField'
         geisorate,
         @Semantics.amount.currencyCode: 'CukyField'
         pvtisorate,
         @Semantics.amount.currencyCode: 'CukyField'
         nursrate,
         @Semantics.amount.currencyCode: 'CukyField'
         paedwrdrate,
         @Semantics.amount.currencyCode: 'CukyField'
         picurate,
         @Semantics.amount.currencyCode: 'CukyField'
         nicurate,
         @Semantics.amount.currencyCode: 'CukyField'
         iculrate,
         @Semantics.amount.currencyCode: 'CukyField'
         burnrate,
         Gedis,
         Icudis,
         Exedis,
         Doudis,
         Sindis,
         Suidis,
         Isodis,
         Outdis,
         geisodis,
         pvtisodis,
         nursdis,
         paedwrddis,
         picudis,
         nicurdis,
         iculdis,
         burndis,
         @EndUserText.label: 'Valid From'
         validfo,
         @EndUserText.label: 'Valid To'
         validto,
         Zcreatedby,
         Zcreatedat,
         Zchngdby,
         Zlcllastchanged,
         Zlastchanged,
         /* Associations */
         _parent : redirected to parent ZC_PAYER_RATE_HD
}
