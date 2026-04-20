@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'MIS for Pharmacy Indent and Bill'
}
@ObjectModel: {
  usageType.dataClass: #MIXED,
  usageType.serviceQuality: #X,
  usageType.sizeCategory: #S
}
define view entity ZC_MIS_PHAR_INDENT_BILL
  as select from ZTF_DIFF_TIMESTAMP_INDENT as indent
    inner join   ZVT_TIME_BUCKETS          as bucket  on  indent.gap_seconds >= bucket.low_sec
                                                      and indent.gap_seconds <= bucket.high_sec
  //  **************************************
  //  location wise fiteration added on 17.11.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG       as pat_reg on pat_reg.customerid = indent.patientid
    inner join   ZC_Userlocation           as uloc    on uloc.user_cb           = $session.user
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
  key indent.patientid,
  key indent.itemno,
  key indent.slno,
  key indent.billno,
  key indent.indno,
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      pat_reg.zloc_detl,
      indent.Qty1,
      indent.molecule,
      indent.drugdes,
      indent.billqty,
      indent.indcdate,
      indent.billcdate,
      indent.indctime,
      indent.billctime,
      indent.gap_seconds,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_TIME_BUCKET', element: 'labels' }, useForValidation: true}]
      @Consumption.filter: {  multipleSelections: true}
      bucket.label as labels,
      indent.gdays,
      indent.ghours,
      indent.gmin,
      indent.gsecond

}
//where
//  indent.gsecond >= 0
