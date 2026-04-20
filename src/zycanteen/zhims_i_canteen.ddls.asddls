@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCANTEEN'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZHIMS_I_CANTEEN
  as select from zcanteen
  //  association [1] to ZOPERATIONAL_CANTEEN_PROCESS as _CANTEEN on  $projection.Patientid = _CANTEEN.Patientid
  //                                                              and $projection.Admid     = _CANTEEN.Admid
{
  key admid                                        as Admid,
  key patientid                                    as Patientid,
      patientname                                  as Patientname,
      bedid                                        as Bedid,
      ward                                         as Ward,
      food                                         as Food,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_CurrencyStdVH',
        entity.element: 'Currency',
        useForValidation: true
      } ]
      cukyfield                                    as Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      rate                                         as Rate,
      admdate                                      as Admdate,

      cast( case   when todate is not initial
                   then todate
                          else  $session.system_date
                   end  as zdate preserving type ) as Todate,
      cast( case  when todate is not initial and todate != admdate
                  then dats_days_between(  admdate , todate )
                  when todate is not initial and todate = admdate
                  then 1
                  when todate is initial and admdate != $session.system_date
                  then dats_days_between(   admdate, $session.system_date )
                  when todate is initial and admdate = $session.system_date
                  then 1
                        else 0
                   end as abap.int4 )              as Zdays,

      cast( case  when todate is not initial and todate != admdate
                  then dats_days_between(  admdate , todate ) * cast( rate as abap.dec( 13, 2 ) )
                  when todate is not initial and todate = admdate
                  then 1 * cast( rate as abap.dec( 13, 2 ) )
                  when todate is initial and admdate != $session.system_date
                  then dats_days_between(   admdate, $session.system_date ) * cast( rate as abap.dec( 13, 2 ) )
                  when todate is initial and admdate = $session.system_date
                  then 1 * cast( rate as abap.dec( 13, 2 ) )
                        else 0
                  end  as abap.dec( 13, 2 ) )      as finalamount,
      //      zdays                                         as Zdays,
      @Semantics.user.createdBy: true
      zcreatedby                                   as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat                                   as Zcreatedat,
      @Semantics.user.localInstanceLastChangedBy: true
      zchangedby                                   as Zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged                              as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged                                 as Zlastchanged
      //      _CANTEEN
}
