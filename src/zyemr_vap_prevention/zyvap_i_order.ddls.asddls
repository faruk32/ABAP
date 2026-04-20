@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View of Vap Prevention Bundle Order'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZYVAP_I_ORDER
  as select from zyvap_bundle_ord as orders
  association to parent ZYVAP_I_BUNDLE as _bundle on  $projection.Zuuid           = _bundle.Zuuid
                                                      and $projection.PatientCode = _bundle.PatientCode
{
  key orders.zuuid           as Zuuid,
  key orders.patient_code    as PatientCode,
  key orders.sid             as Sid,
      orders.bundle_date     as BundleDate,
      orders.m_day           as MDay,
      orders.m_head          as MHead,
      orders.m_vacation      as MVacation,
      orders.m_pud           as MPud,
      orders.m_dvt           as MDvt,
      orders.m_daily         as MDaily,
      orders.m_asp           as MAsp,
      orders.m_regular       as MRegular,
      orders.m_sig           as MSig,
      orders.e_day           as EDay,
      orders.e_head          as EHead,
      orders.e_vacation      as EVacation,
      orders.e_pud           as EPud,
      orders.e_dvt           as EDvt,
      orders.e_daily         as EDaily,
      orders.e_asp           as EAsp,
      orders.e_regular       as ERegular,
      orders.e_sig           as ESig,
      orders.n_day           as NDay,
      orders.n_head          as NHead,
      orders.n_vacation      as NVacation,
      orders.n_pud           as NPud,
      orders.n_dvt           as NDvt,
      orders.n_daily         as NDaily,
      orders.n_asp           as NAsp,
      orders.n_regular       as NRegular,
      orders.n_sig           as NSig,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchangedby      as Zchangedby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _bundle
}
