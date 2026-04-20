@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy Bill Header: Drug Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_PHAR_DRUG_ITM
  as projection on ZHIMS_I_PHAR_drug_itm
{
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_PATIENT_REG', element: 'zpatient_id' }}]
      //      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}

  key ZpatientId,
  key ZpharBillNo,
  key AdmId,
  key ItmNo,
  key Stlocation,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_phar_drugopd', element: 'Description' },
      additionalBinding: [{ localElement: 'Batch', element: 'Batch', usage: #RESULT  },

                         {  localElement: 'Stlocation', element: 'StorageLocation', usage: #FILTER },
                         { localElement: 'DrugBatch', element: 'Material', usage: #RESULT  },
                         { localElement: 'QuanField', element: 'MaterialBaseUnit', usage: #RESULT  },
                         { localElement: 'ExpDt', element: 'Expdate', usage: #RESULT  },
                         { localElement: 'CukyField', element: 'CUKY', usage: #RESULT  },
                         { localElement: 'Zrate', element: 'Price', usage: #RESULT  }
      ] }]
      //@Consumption.valueHelpDefinition: [{entity: { name: 'zvh_phar_drugopd', element: 'Description' },
      //         additionalBinding: [{ localElement: 'Batch', element: 'Batch', usage: #RESULT  },
      ////                            { localElement: 'moleculedes', element: 'Moleculename', usage: #FILTER  },
      ////                            {  localElement: 'Stlocation', element: 'StorageLocation', usage: #FILTER },
      //                            { localElement: 'DrugBatch', element: 'Material', usage: #RESULT  },
      //                            { localElement: 'QuanField', element: 'MaterialBaseUnit', usage: #RESULT  },
      //                            { localElement: 'ExpDt', element: 'Expdate', usage: #RESULT  },
      //                            { localElement: 'CukyField', element: 'CUKY', usage: #RESULT  },
      //                            { localElement: 'Zrate', element: 'Price', usage: #RESULT  }
      //         ]}]
      Drugdes,
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_phar_drug', element: 'Material' },
      //      additionalBinding: [{ localElement: 'Batch', element: 'Batch', usage: #RESULT  },
      //                         { localElement: 'MaterialGroup', element: 'Moleculename', usage: #FILTER  },
      //                         {  localElement: 'Stlocation', element: 'StorageLocation', usage: #FILTER },
      //      //                          { localElement: 'Zqty', element: 'quantity', usage: #FILTER_AND_RESULT  },
      //                         { localElement: 'QuanField', element: 'MaterialBaseUnit', usage: #RESULT  },
      //                         { localElement: 'ExpDt', element: 'Expdate', usage: #RESULT  },
      //                         { localElement: 'Zrate', element: 'Price', usage: #RESULT  }
      //   ]}]
      DrugBatch,
      //            @Consumption.valueHelpDefinition: [{ entity.name: 'ztest_batch', entity.element: 'Batch' }]
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_phar_drug', element: 'Batch' },
      //      additionalBinding: [{ localElement: 'DrugBatch', element: 'Material' , usage: #FILTER  },
      //                          {  localElement: 'MaterialGroup', element: 'Moleculename', usage: #FILTER },
      //                          {  localElement: 'Stlocation', element: 'StorageLocation', usage: #FILTER }]
      //      }]
      Batch,
      ExpDt,
      @Semantics.currencyCode: true
      @Consumption.valueHelpDefinition: [{ entity:{ name:'I_Currency' , element: 'Currency'}}]
      CukyField,
      QuanField,
      @Semantics.amount.currencyCode: 'CukyField'
      Zrate,
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      Zqty,
      @Semantics.quantity.unitOfMeasure: 'QuanField'
      Indent_qty,
      ZdiscPer,
      @Semantics.amount.currencyCode: 'CukyField'
      ZdiscAmt,
      @Semantics.amount.currencyCode: 'CukyField'
      ZnetAmt,
      cancel,
      cancel_rsn,
      remarks,
      Candt,
      Cancelby,
      canceltime,
      returned,
      returnby,
      return_rsn,
      returntime,
      ZcreatedBy,
      ZcreatedAt,
      ZchangedBy,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      //      _phr_hdr
      _pharBill : redirected to parent ZHIMS_C_PHAR_BILL
}
where
     Stlocation = 'KLOP'
  or Stlocation = 'SLOP'
