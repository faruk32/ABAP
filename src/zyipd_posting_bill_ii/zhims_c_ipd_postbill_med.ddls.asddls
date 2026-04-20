@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View ZHIMS_I_IPD_POSTBILL_MED'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_MED
  as projection on ZHIMS_I_IPD_POSTBILL_MED
{
  key    zpatient_id,
         @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_ITEM_PHR', entity.element: 'subbillno',
             additionalBinding: [
                                      {localElement: 'adm_id', element: 'admid', usage: #FILTER},
                                      {localElement: 'stlocation', element: 'stlocation', usage: #RESULT},
                                      {localElement: 'itm_no', element: 'subbillitemno', usage: #RESULT} ]
             } ]
         @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
         @EndUserText.label: 'Pharmacy Bill No'
  key    zphar_bill_no,
  key    adm_id,
         @EndUserText.label: 'Pharmacy item No'
  key    itm_no,
         @EndUserText.label: 'Storage location'
  key    stlocation,
         @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_molecule_group', element: 'Moleculename' } } ]
         @Search.defaultSearchElement: true
         matkl,
         drug_batch,
         @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_phar_drugipd', element: 'Description' },
         additionalBinding: [{ localElement: 'batch', element: 'Batch', usage: #RESULT  },
                           { localElement: 'matkl', element: 'Moleculename', usage: #FILTER  },
                           {  localElement: 'stlocation', element: 'StorageLocation', usage: #FILTER },
                           { localElement: 'drug_batch', element: 'Material', usage: #RESULT  },
                           { localElement: 'quan_field', element: 'MaterialBaseUnit', usage: #RESULT  },
                           { localElement: 'exp_dt', element: 'Expdate', usage: #RESULT  },
                           { localElement: 'cuky_field', element: 'CUKY', usage: #RESULT  },
                           { localElement: 'zrate', element: 'Price', usage: #RESULT  }
         ]}]
         drug_des,
         batch,
         exp_dt,
         cuky_field,
         quan_field,
         @Semantics.amount.currencyCode: 'cuky_field'
         zrate,
         @Semantics.quantity.unitOfMeasure: 'quan_field'
         zqty,
         zdisc_per,
         @Semantics.amount.currencyCode: 'cuky_field'
         zdisc_amt,
         @Semantics.amount.currencyCode: 'cuky_field'
         znet_amt,
         cancel_rsn,
         remarks,
         display,
         zadd,
         zcreatedby,
         zcreatedat,
         zchngdby,
         zchngdat,
         zlcllastchanged,
         zlastchanged,
         /* Associations */
         _HDR  : redirected to parent ZHIMS_C_IPD_POSTBILL_MED_HD,
         _ROOT : redirected to ZHIMS_C_IPD_POSTBILL_HD
}
