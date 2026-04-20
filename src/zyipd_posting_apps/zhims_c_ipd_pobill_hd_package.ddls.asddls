@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of POBILL_HD_PACKAGE'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_IPD_POBILL_HD_PACKAGE
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_POBILL_HD_PACKAGE
{
     @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_HD', entity.element: 'patient_id',
             additionalBinding: [
             { localElement: 'adm_id', element: 'adm_id', usage: #RESULT },
             { localElement: 'patname', element: 'full_name', usage: #RESULT }
             ], useForValidation: true
              } ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key patient_id,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_HD', entity.element: 'adm_id',
           additionalBinding: [
           { localElement: 'patient_id', element: 'patient_id', usage: #RESULT },
           { localElement: 'patname', element: 'full_name', usage: #RESULT }
           ], useForValidation: true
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
      _dt      : redirected to ZHIMS_C_IPD_POBILLADM_PKG_DT,
      _PACKAGE : redirected to composition child ZHIMS_C_IPD_POBILLADM_PKG_HDR,
      _role    : redirected to ZHIMS_C_IPD_POBILLADM_PKG_ROLE,
      _srv     : redirected to ZHIMS_C_IPD_POBILLADM_PKG_SRV,
      _subhdr  : redirected to ZHIMS_C_IPD_POBILLADM_PKG_SUB
}
