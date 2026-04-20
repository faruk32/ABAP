@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View of Cauti Prevention Bundle Order'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZYCAUTI_I_ORDER
  as select from zycaut_or_bundle as orders
  association to parent ZYCAUTI_I_BUNDLE as _bundle on  $projection.Zuuid       = _bundle.Zuuid
                                                    and $projection.PatientCode = _bundle.PatientCode
{
  key orders.zuuid        as Zuuid,
  key orders.patient_code as PatientCode,
  key orders.sid          as Sid,
      orders.zdate        as Zdate,
      orders.mainshift    as mainshift,
      orders.m_day        as MDay,
      orders.m_close      as MClose,
      orders.m_keep       as MKeep,
      orders.m_unob       as MUnob,
      orders.m_meatal     as MMeatal,
      orders.m_secure     as MSecure,
      orders.m_review     as MReview,
      orders.m_appro      as MAppro,
      orders.m_properly   as MProperly,
      orders.m_sig        as MSig,
      orders.e_day        as EDay,
      orders.e_close      as EClose,
      orders.e_keep       as EKeep,
      orders.e_unob       as EUnob,
      orders.e_meatal     as EMeatal,
      orders.e_secure     as ESecure,
      orders.e_review     as EReview,
      orders.e_appro      as EAppro,
      orders.e_properly   as EProperly,
      orders.e_sig        as ESig,
      orders.n_day        as NDay,
      orders.n_close      as NClose,
      orders.n_keep       as NKeep,
      orders.n_unob       as NUnob,
      orders.n_meatal     as NMeatal,
      orders.n_secure     as NSecure,
      orders.n_review     as NReview,
      orders.n_appro      as NAppro,
      orders.n_properly   as NProperly,
      orders.n_sig        as NSig,
      zcreatedby          as Zcreatedby,
      zcreatedat          as Zcreatedat,
      zchangedby          as Zchangedby,
      zlcllastchanged     as Zlcllastchanged,
      zlastchanged        as Zlastchanged,
      _bundle
}
