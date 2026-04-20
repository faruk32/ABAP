@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for IPD Drug'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_IPD_PHAR_DRUG
  as projection on ZHIMS_I_IPD_PHAR_DRUG

{

  key    ZpatientId,
  key    ZpharBillNo,
  key    AdmId,
  key    ItmNo,
  key    Stlocation,

         @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_molecule_group', element: 'Moleculename' } } ]
         @Search.defaultSearchElement: true
         moleculedes,
         @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_phar_drugipd', element: 'Description' },
         additionalBinding: [{ localElement: 'Batch', element: 'Batch', usage: #RESULT  },
                            { localElement: 'moleculedes', element: 'Moleculename', usage: #FILTER  },
                            {  localElement: 'Stlocation', element: 'StorageLocation', usage: #FILTER },
                            { localElement: 'DrugBatch', element: 'Material', usage: #RESULT  },
                            { localElement: 'QuanField', element: 'MaterialBaseUnit', usage: #RESULT  },
                            { localElement: 'ExpDt', element: 'Expdate', usage: #RESULT  },
                            { localElement: 'CukyField', element: 'CUKY', usage: #RESULT  },
                            { localElement: 'Zrate', element: 'Price', usage: #RESULT  }
         ]}]
         Drugdes,
         DrugBatch,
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
         zsprflag,
         Cancelby,
         canceltime,
         ZcreatedBy,
         ZcreatedAt,
         ZchangedBy,
         Zlcllastchanged,
         Zlastchanged,
         /* Associations */
         //      _phr_hdr
         @Search.defaultSearchElement: true
         _pharBill : redirected to parent ZHIMS_C_PHAR_BILL
}
where
  Stlocation = 'KLIP' or Stlocation = 'SLIP'
  
