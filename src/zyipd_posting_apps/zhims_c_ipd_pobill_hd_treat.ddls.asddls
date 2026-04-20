@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Basic View For Posting Bill Surgery Head'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZHIMS_C_IPD_POBILL_HD_TREAT
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_POBILL_HD_TREAT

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
      @EndUserText: {
        label: 'EITHER IPD',
        quickInfo: 'IPD EITHER'
      }
      either,
      @EndUserText: {
        label: 'IPD BILL',
        quickInfo: 'Ipd bill no'
      }
      ipd_bill,
      patname,
      zdate,
      ztime,
      @EndUserText: {
        label: 'Status',
        quickInfo: 'Patient Bill Status'
      }
      status,
      tparefno,
      @EndUserText: {
        label: '',
        quickInfo: 'Status Change Count'
      }
      statcount,
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      secamt,
      @EndUserText: {
        label: 'Gross Amount',
        quickInfo: 'Gross Amount'
      }
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      gross_amount,
      @EndUserText: {
        label: 'Gross Amount',
        quickInfo: 'Gross Amount'
      }
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      befr_gross_amount,
      @EndUserText: {
        label: 'package amount',
        quickInfo: 'Package Amount'
      }
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      package_amount,
      @EndUserText: {
        label: 'Excess Amount',
        quickInfo: 'Excess amount'
      }
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      excess_amount,
      @EndUserText: {
        label: 'Sarvice Charge',
        quickInfo: 'Total Sarvice Charge'
      }
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      service_charge,
      disc_per,
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      zdisc_amt,
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      znet_amt,
      @EndUserText: {
        label: 'Amount',
        quickInfo: 'Amount'
      }
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      amount,
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      afterd_net_amount,
      @EndUserText: {
        label: 'Gross Amount',
        quickInfo: 'Gross Amount'
      }
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      annex_gross_amount,
      @EndUserText: {
        label: 'Sarvice Charge',
        quickInfo: 'Total Sarvice Charge'
      }
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      annex_service_charge,
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      annex_znet_amt,
      inadd_items,
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      non_sec_amt,
      @Semantics: {
        amount.currencyCode: 'Cuky'
      }
      co_payment_amt,
      @EndUserText: {
        label: 'Approved',
        quickInfo: 'Approved'
      }
      approved,
      @EndUserText: {
        label: 'Approved',
        quickInfo: 'Approved'
      }
      gstin_no,
      @Semantics.currencyCode: true
      cuky,
      @EndUserText: {
        label: 'Attachment',
        quickInfo: 'attachment'
      }
      proattachment,
      @EndUserText: {
        label: '',
        quickInfo: 'File Name'
      }
      profilename,
      @EndUserText: {
        label: '',
        quickInfo: 'mime type'
      }
      promimetype,
      @EndUserText: {
        label: 'Attachment',
        quickInfo: 'attachment'
      }
      finalattachment,
      @EndUserText: {
        label: '',
        quickInfo: 'File Name'
      }
      finalfilename,
      @EndUserText: {
        label: '',
        quickInfo: 'mime type'
      }
      finalmimetype,
      @EndUserText: {
        label: 'Attachment',
        quickInfo: 'attachment'
      }
      part2attachment,
      @EndUserText: {
        label: '',
        quickInfo: 'File Name'
      }
      part2filename,
      @EndUserText: {
        label: '',
        quickInfo: 'mime type'
      }
      part2mimetype,
      @EndUserText: {
        label: 'User Name',
        quickInfo: 'User Name'
      }
      @Semantics: {
        user.createdBy: true
      }
      zcreatedby,
      @EndUserText: {
        label: 'User Name',
        quickInfo: 'User Name'
      }
      @Semantics: {
        user.lastChangedBy: true
      }
      zchngdby,
      @EndUserText: {
        label: 'Changed On',
        quickInfo: 'Local Instance Last Change Date Time'
      }
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      zlcllastchanged,
      @EndUserText: {
        label: 'Changed On',
        quickInfo: 'Last Change Date Time'
      }
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      zlastchanged,
      _TREATMENT : redirected to composition child ZHIMS_C_IPDPST_EMR_NRL_TREAT
}
