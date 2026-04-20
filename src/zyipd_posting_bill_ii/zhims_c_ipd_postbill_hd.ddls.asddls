@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for ZYIPD_POSTBIL_HD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_IPD_POSTBILL_HD
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_POSTBILL_HD
{
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_HD', entity.element: 'patient_id',
             additionalBinding: [
             { localElement: 'adm_id', element: 'adm_id', usage: #RESULT },
             { localElement: 'patname', element: 'full_name', usage: #RESULT }

             ]
              } ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key patient_id,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_HD', entity.element: 'adm_id',
           additionalBinding: [
           { localElement: 'patient_id', element: 'patient_id', usage: #RESULT },
           { localElement: 'patname', element: 'full_name', usage: #RESULT }

           ]
            } ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}

  key adm_id,
      either,
      ipd_bill,
      patname,
      zdate,
      ztime,
      status,

      tparefno,
      statcount,
      @Semantics.amount.currencyCode: 'Cuky'
      secamt,
      @Semantics.amount.currencyCode: 'Cuky'
      gross_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      befr_gross_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      package_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      excess_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      service_charge,
      disc_per,
      @Semantics.amount.currencyCode: 'Cuky'
      zdisc_amt,
      @Semantics.amount.currencyCode: 'Cuky'
      znet_amt,
      @Semantics.amount.currencyCode: 'Cuky'
      amount,
      @Semantics.amount.currencyCode: 'Cuky'
      afterd_net_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      annex_gross_amount,
      @Semantics.amount.currencyCode: 'Cuky'
      annex_service_charge,
      @Semantics.amount.currencyCode: 'Cuky'
      annex_znet_amt,
      inadd_items,
      @Semantics.amount.currencyCode: 'Cuky'
      non_sec_amt,
      @Semantics.amount.currencyCode: 'Cuky'
      co_payment_amt,
      approved,
      gstin_no,
      cuky,
      proattachment,
      profilename,
      promimetype,
      finalattachment,
      finalfilename,
      finalmimetype,
      part2attachment,
      part2filename,
      part2mimetype,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      /* Associations */
      _DOC     : redirected to composition child ZHIMS_C_IPD_POSTBILL_DOC,
      _MEDHD   : redirected to composition child ZHIMS_C_IPD_POSTBILL_MED_HD,
      _MED     : redirected to ZHIMS_C_IPD_POSTBILL_MED,
      _SPRHD   : redirected to composition child ZHIMS_C_IPD_POSTBILL_SPR_HD,
      _SPR     : redirected to ZHIMS_C_IPD_POSTBILL_SPR,
//      _SURGDR  : redirected to composition child ZHIMS_C_IPD_POSTBILL_SURG_DRUG,
//      _SURGMA  : redirected to composition child ZHIMS_C_IPD_POSTBILL_SURG_MATE,
//      _SURGRO  : redirected to composition child ZHIMS_C_IPD_POSTBILL_SURG_ROLE,
      _DELITEM : redirected to composition child ZHIMS_C_IPD_POSTBILL_DEL_ITEM
}
