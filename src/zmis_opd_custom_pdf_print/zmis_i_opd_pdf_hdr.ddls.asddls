@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Base View: OPD MIS for Receipt & Refund (PDF) - Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZMIS_I_OPD_PDF_HDR
  as select from zmis_opd_pdf_hd
  composition [1..*] of ZMIS_I_OPD_PDF_RCPT_ITM as _rcpt_item
  composition [1..*] of ZMIS_I_OPD_PDF_RFND_ITM as _rfnd_item
{
  key opd_bill                 as OpdBill,
      mis_frm_date             as MisFrmDate,
      mis_to_date              as MisToDate,
      zuser                    as Zuser,
      cr_tmstmp                as CrTmstmp,
      rcptno                   as Rcptno,
      rcptdate                 as Rcptdate,
      mis_frm_time             as MisFrmTime,
      mis_to_time              as MisToTime,
      @Semantics.amount.currencyCode: 'Cuky'
      tot_amt                  as TotAmt,
      cuky                     as Cuky,
      attachment               as Attachment,
      filename                 as Filename,
      mimetype                 as Mimetype,
      zcreatedby               as Zcreatedby,
      zcreatedat               as Zcreatedat,
      zchngdby                 as Zchngdby,
      zlcllastchanged          as Zlcllastchanged,
      zlastchanged             as Zlastchanged,
      $session.user            as system_user,
      $session.client          as system_client,
      $session.system_language as system_language,
      _rcpt_item,
      _rfnd_item
}

//  composition [0..*] of ZMIS_I_OPD_PDF_ITM as _item
//{
//  key opd_bill        as BillNo,
//      rcptno          as Rcptno,
//      rcptdate        as RcptDate,
//      mis_frm_date    as MisFrmDate,
//      mis_frm_time    as MisFrmTime,
//      mis_to_date     as MisToDate,
//      mis_to_time     as MisToTime,
//      cr_tmstmp       as CrTmstmp,
//      @Semantics.amount.currencyCode: 'Cuky'
//      tot_amt         as TotAmt,
//      zuser           as Zuser,
//      cuky            as Cuky,
//      attachment      as Attachment,
//      filename        as Filename,
//      mimetype        as Mimetype,
//      @Semantics.user.createdBy: true
//      zcreatedby      as Zcreatedby,
//      @Semantics.systemDateTime.createdAt: true
//      zcreatedat      as Zcreatedat,
//      @Semantics.user.lastChangedBy: true
//      zchngdby        as Zchngdby,
//      @Semantics.systemDateTime.localInstanceLastChangedAt: true
//      zlcllastchanged as Zlcllastchanged,
//      @Semantics.systemDateTime.lastChangedAt: true
//      zlastchanged    as Zlastchanged,
//      _item
//}
