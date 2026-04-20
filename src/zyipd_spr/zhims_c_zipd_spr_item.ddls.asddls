@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'proj view : ZIPD_SPR_ITEM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity zhims_c_zipd_spr_item
  as projection on zhims_i_zipd_spr_item
{
       //       @UI.hidden: true
  key  AdmId,
       //       @UI.hidden: true
  key  Patientid,
       //       @Search.defaultSearchElement: true
       @UI.hidden: true
  key  Sprno,
  key  Zdate,
       @UI.hidden: true
  key  Slno,
       @ObjectModel.text.element: [ 'Bedtyp' ]
       Bedno,
       Bedtyp,
       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PAYER_RATE_ITEM', entity.element: 'payer'
       //       additionalBinding: [
       //                                 {localElement: 'Sarvpackage', element: 'matdesc', usage: #FILTER},
       //                                 {localElement: 'Matnr', element: 'matnr', usage: #FILTER},
       ////                           {localElement: 'Charge', element: 'rate', usage: #RESULT},
       ////                           {localElement: 'CukyField', element: 'cuky_field', usage: #RESULT},
       //                                 {localElement: 'Matgrp', element: 'matgrp', usage: #FILTER} ]
       }]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       @UI.hidden: true
       Payer,
       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PAYER_RATE_ITEM', entity.element: 'uhid'
       //       additionalBinding: [
       //                                 {localElement: 'Sarvpackage', element: 'matdesc', usage: #FILTER},
       //                                 {localElement: 'Matnr', element: 'matnr', usage: #FILTER},
       ////                           {localElement: 'Charge', element: 'rate', usage: #RESULT},
       ////                           {localElement: 'CukyField', element: 'cuky_field', usage: #RESULT},
       //                                 {localElement: 'Matgrp', element: 'matgrp', usage: #FILTER} ]
       }]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       @UI.hidden: true
       Payeruhid,
       //       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_PAYER_RATE_ITEM', entity.element: 'pname',
       //       additionalBinding: [
       //                                 {localElement: 'Payer', element: 'payer', usage: #FILTER},
       //                                 {localElement: 'Payeruhid', element: 'uhid', usage: #FILTER} ]
       ////                                 {localElement: 'Matnr', element: 'matnr', usage: #FILTER},
       //////                           {localElement: 'Charge', element: 'rate', usage: #RESULT},
       //////                           {localElement: 'CukyField', element: 'cuky_field', usage: #RESULT},
       ////                                 {localElement: 'Matgrp', element: 'matgrp', usage: #FILTER} ]
       //       }]
       //       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       @UI.hidden: true
       //       Payerdes,
       //       @Consumption.filter.defaultValue: 'EA'
       QuanField,

       @UI.hidden: true
       Matnr,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_SER_IPD', entity.element: 'MaterialDescription',useForValidation: true ,
       additionalBinding: [
       //                                 {localElement: 'Payer', element: 'payer', usage: #FILTER},
       //                                 {localElement: 'Payeruhid', element: 'uhid', usage: #FILTER},
       //                                 {localElement: 'Payerdes', element: 'pname', usage: #FILTER},
                                 {localElement: 'Matnr', element: 'Material', usage: #RESULT},
       //                           {localElement: 'Charge', element: 'rate', usage: #RESULT},
       //                           {localElement: 'CukyField', element: 'cuky_field', usage: #RESULT},
                                 {localElement: 'Matgrp', element: 'ProductGroup', usage: #RESULT} ]
       } ]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       Sarvpackage,
       //       ServiceTag,
       //       ServiceCriticality,
       ServiceTypeTag,
       ServiceTypeCriticality,
       //       ServiceTypeTag,
       //       ServiceTypeCriticality,
       //       @UI.hidden: true
       Matgrp,

       @Semantics.quantity.unitOfMeasure: 'QuanField'
       @Consumption.filter.defaultValue: '1'
       Zqty,
       @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency'}, useForValidation: true }]
       //       @Consumption.defaultValue: 'INR'
       CukyField,
       @Semantics.amount.currencyCode: 'CukyField'
       Charge,
       @Semantics.amount.currencyCode: 'CukyField'
       Amt,
       Cancle,
       @UI.hidden: true
       Cancelrsn,
       @UI.hidden: true
       Calremarks,
       @UI.multiLineText: true
       Remark,
       @UI.hidden: true
       Candt,
       @UI.hidden: true
       Cancelby,
       @UI.hidden: true
       Boolean,
       @Consumption.valueHelpDefinition: [{ entity:{
       name: 'zvh_approved', element: 'value_low'},
       distinctValues: true, useForValidation: true}]
       @EndUserText.label: 'Approved'
       @UI.hidden: true
       Apprv,
       doctorid,
       @Search.fuzzinessThreshold: 0.7
       @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' },
       additionalBinding: [{ localElement: 'doctorid' , element: 'DoctorId' , usage: #RESULT  }] }]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
       doctorname,
       pharbill,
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
       /* Associations */
       _parent : redirected to parent zhims_c_zipd_spr
}
