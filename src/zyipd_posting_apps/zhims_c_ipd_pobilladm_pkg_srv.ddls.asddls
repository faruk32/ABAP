@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for PKG Service'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_IPD_POBILLADM_PKG_SRV
  as projection on ZHIMS_I_IPD_POBILLADM_PKG_SRV
{
  key zuuid,
      @Search.defaultSearchElement: true
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_PACK_SERVICE', entity.element: 'admid',
        additionalBinding: [{ localElement: 'patient_id', element: 'patientid', usage: #FILTER_AND_RESULT },
        { localElement: 'service', element: 'matdesc', usage: #FILTER_AND_RESULT},
        { localElement: 'billhead', element: 'billhead', usage: #FILTER_AND_RESULT},
        { localElement: 'subbillhead', element: 'subbillhead', usage: #FILTER_AND_RESULT}
        ] } ]
  key adm_id,
  key patient_id,
  key admpack,
  key item_no,
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_PACK_SERVICE', entity.element: 'matdesc',
      additionalBinding: [
      //      { localElement: 'pkgdate', element: 'Currentdate', usage: #FILTER },
      { localElement: 'patient_id', element: 'patientid', usage: #FILTER_AND_RESULT },
      { localElement: 'adm_id', element: 'admid', usage: #FILTER},
//      { localElement: 'matgrp', element: 'matgrp', usage: #FILTER_AND_RESULT},
      { localElement: 'billhead', element: 'billhead', usage: #FILTER_AND_RESULT},
      { localElement: 'subbillhead', element: 'subbillhead', usage: #FILTER_AND_RESULT},
      { localElement: 'quanty', element: 'qty', usage: #RESULT}
      ] } ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      service,
      matnr,
      matgrp,
      @Semantics.quantity.unitOfMeasure: 'quan'
      quanty,
      quan,
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      @UI.hidden: true
      limit,
      pkgdate,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_PACK_SERVICE', entity.element: 'billhead',
      additionalBinding: [{ localElement: 'patient_id', element: 'patientid', usage: #FILTER_AND_RESULT },
      { localElement: 'adm_id', element: 'admid', usage: #FILTER},
      { localElement: 'service', element: 'matdesc', usage: #FILTER},
      { localElement: 'subbillhead', element: 'subbillhead', usage: #RESULT}
      ] } ]
      billhead,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_PACK_SERVICE', entity.element: 'subbillhead',
      additionalBinding: [{ localElement: 'patient_id', element: 'patientid', usage: #FILTER_AND_RESULT },
      { localElement: 'adm_id', element: 'admid', usage: #FILTER_AND_RESULT},
      { localElement: 'service', element: 'matdesc', usage: #FILTER},
      { localElement: 'billhead', element: 'billhead', usage: #FILTER}
      ] } ]
      subbillhead,
      @UI.hidden: true
      zlcllastchanged,
      @UI.hidden: true
      zlastchanged,
      _HDR  : redirected to parent ZHIMS_C_IPD_POBILLADM_PKG_HDR,
      _ROOT : redirected to ZHIMS_C_IPD_POBILL_HD_PACKAGE
}
