@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View ZHIMS_I_IPD_POSTBILL_SURG_DRUG'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_SURG_DRUG
  as projection on ZHIMS_I_IPD_POSTBILL_SURG_DRUG
{
  key admid,
      @UI.hidden: true
  key patientid,
  key itemno,
  key sydate,
      material,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'YVH_IPD_SURG_DRUG_MATE', entity.element: 'Description' ,
        additionalBinding: [
                            { localElement: 'material', element: 'Material', usage: #RESULT  },
                            { localElement: 'expdate', element: 'Expdate', usage: #RESULT  },
                            { localElement: 'batch', element: 'Batch', usage: #RESULT  },
      //                            { localElement: 'Quan', element: 'Qty', usage: #FILTER_AND_RESULT  },
                            { localElement: 'stlocation', element: 'StorageLocation', usage: #FILTER  },
                            { localElement: 'rate', element: 'Price', usage: #RESULT  },
                            { localElement: 'cuky_Field', element: 'CUKY', usage: #RESULT  }
                            ],useForValidation: true, distinctValues: true }]

      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      drug,
      batch,
      expdate,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_STORAGE_LOCATION_SURGERY', entity.element: 'value_low', useForValidation: true  }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      stlocation,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency'}, useForValidation: true }]
      cuky_field,
      @Semantics.amount.currencyCode :'cuky_Field'
      rate,
      unit_field,
      @Semantics.quantity.unitOfMeasure :'unit_Field'
      quan,
      @UI.hidden: true
      uom,
      cancel_rsn,
      remarks,
      cancel,
      candt,
      cancelby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      _HDR  : redirected to parent ZHIMS_C_IPD_PROBILL_SURG_DTLS,
      _ROOT : redirected to ZHIMS_C_IPD_POBILL_HD_SURGERY
}
