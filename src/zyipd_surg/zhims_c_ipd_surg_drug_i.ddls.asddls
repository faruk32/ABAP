@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for IPD Surgery Drug Batch item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_IPD_SURG_DRUG_I
  as projection on ZHIMS_I_IPD_SURG_DRUG_I
{
  key Admid,
      @UI.hidden: true
  key Patientid,
  key Itemno,
  key Sydate,
      Material,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{ entity.name: 'YVH_IPD_SURG_DRUG_MATE', entity.element: 'Description' ,
        additionalBinding: [
                            { localElement: 'Material', element: 'Material', usage: #RESULT  },
                            { localElement: 'Expdate', element: 'Expdate', usage: #RESULT  },
                            { localElement: 'Batch', element: 'Batch', usage: #RESULT  },
      //                            { localElement: 'Quan', element: 'Qty', usage: #FILTER_AND_RESULT  },
                            { localElement: 'stlocation', element: 'StorageLocation', usage: #FILTER  },
                            { localElement: 'Rate', element: 'Price', usage: #RESULT  },
                            { localElement: 'CukyField', element: 'CUKY', usage: #RESULT  }
                            ],useForValidation: true, distinctValues: true }]

      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Drug,
      Batch,
      Expdate,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_STORAGE_LOCATION_SURGERY', entity.element: 'value_low', useForValidation: true  }]
     
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      stlocation,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency'}, useForValidation: true }]
      CukyField,
      @Semantics.amount.currencyCode :'CukyField'
      Rate,
      UnitField,
      @Semantics.quantity.unitOfMeasure :'UnitField'
      Quan,
      @UI.hidden: true
      Uom,
      Cancelrsn,
      Remarks,
      Cancel,
      Candt,
      Cancelby,
      Zcreatedat,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _parent : redirected to parent ZHIMS_C_IPD_SURG_HDR
}
