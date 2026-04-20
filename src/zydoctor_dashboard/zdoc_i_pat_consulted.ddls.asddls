@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Patient Consulted of Doctor'
@Metadata.ignorePropagatedAnnotations: true
@VDM.viewType: #BASIC
define view entity ZDOC_I_PAT_CONSULTED
  as select from    ZDOC_I_PAT_BOOKED   as _book

    left outer join ZMIS_E_PRESCRIPTION as _Epres on _Epres.opd_bill = _book.OpdId
  //    association [0..1] to ZMIS_E_PRESCRIPTION as _Epres on _Epres.opd_bill = _book.OpdId
{
  key _book.OpdId,
  key _book.Doctorid,
      _book.BookDate,
      _book.PatientId,
      _book.Payeruhid,
      //      _book.Docname,

      case
      when _Epres.opd_bill is not initial
      then
          'CONSULTED'
          else 'QUEUE'
          end as status

      
}
