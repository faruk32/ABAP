@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS FOR OPD Receipt list'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZMIS_OPD_RCPT_C
  as select from ZMIS_OPD_RCPT       as rcpt
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = rcpt.pat_code
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user
                                                and(
                                                  (
                                                    uloc.Location         = pat_reg.zloc_detl
                                                  )
                                                  or(
                                                    uloc.Location         = ''
                                                    and pat_reg.zloc_detl = 'KOLKATA'
                                                    or pat_reg.zloc_detl  = 'SILIGURI'
                                                  )
                                                )
{
  key rcpt.billno,
  key rcpt.slno,
  key rcpt.payer,
  key rcpt.payeruhid,
      @Consumption.valueHelpDefinition: [
          { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}
          ]
      pat_reg.zloc_detl as Location,
      rcpt.paymentmode,
      rcpt.rcptno,
      rcpt.pat_name,
      rcpt.pat_code,
      rcpt.paymentdoneby,
      @Semantics.amount.currencyCode: 'cuky'
      rcpt.rcpt_amnt,
      rcpt.marchantbank,
      rcpt.traceno,
      rcpt.approvalcode,
      rcpt.ecsno,
      rcpt.chequeno,
      rcpt.documentsno,
      rcpt.bank,
      rcpt.cuky,
      @Semantics.amount.currencyCode: 'cuky'
      rcpt.total_rcpt_amnt,
      @Semantics.amount.currencyCode: 'cuky'
      rcpt.total_billamt,
      @Semantics.amount.currencyCode: 'cuky'
      rcpt.total_rfndamt,
      @EndUserText.label: 'Bill Date'
      rcpt.billdate,
      rcpt.billtype,
      rcpt.zcreatedby,
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'PersonFullName'},
       distinctValues: true, useForValidation: true }]
      rcpt.createdby,
      rcpt.zcreatedat,
      rcpt.zchngdby,
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'PersonFullName'},
      distinctValues: true, useForValidation: true }]
      rcpt.changedby,
      rcpt.zllastchanged,
      rcpt.zlastchanged,
      /* Associations */
      rcpt._parent
}
