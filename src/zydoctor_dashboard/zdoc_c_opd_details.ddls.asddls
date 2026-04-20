@EndUserText.label: 'Doctor OPD Dashboard'
@AccessControl.authorizationCheck: #NOT_REQUIRED
//@VDM.viewType: #CONSUMPTION
//@Analytics.query: true
@Metadata.allowExtensions: true

@UI.headerInfo: {
  typeName: 'Doctor Dashboard',
  typeNamePlural: 'Doctor Dashboard'
}


define view entity ZDOC_C_OPD_DETAILS
  as select from ZDOC_I_PAT_CONSULTED as _doc
  /* Navigation Associations */
  association [*] to ZDOC_PATIENT_DETAILS as _BookedPatients on  _BookedPatients.PatientId = _doc.PatientId
                                                                and _BookedPatients.BookDate = _doc.BookDate
 association [0..*] to ZVH_PAYER_UHID as _Payer on  _Payer.Payerid = _doc.Payeruhid
  //                                                                   and _BookedPatients.status   = 'BOOKED'

  //  association [0..*] to ZDOC_PATIENT_DETAILS as _ConsultedPatients on  _ConsultedPatients.Doctorid = _doc.Doctorid
  //                                                                   and _ConsultedPatients.BookDate = _doc.BookDate
  //                                                                   and _ConsultedPatients.status   = 'CONSULTED'
  //
  //  association [0..*] to ZDOC_PATIENT_DETAILS as _QueuePatients     on  _QueuePatients.Doctorid = _doc.Doctorid
  //                                                                   and _QueuePatients.BookDate = _doc.BookDate
  //                                                                   and _QueuePatients.status   = 'QUEUE'
{
        //      @UI.lineItem: [{ position: 1, importance: #HIGH }]
        //      @UI.selectionField: [{ position: 10 }]
  key   _doc.Doctorid,
        //      @UI.lineItem: [{ position: 5, importance: #HIGH }]
        //      @UI.selectionField: [{ position: 20 }]
  key   _doc.OpdId,
        _doc.BookDate,
//        _doc.PatientId,
        _doc.status,
        _BookedPatients.PatientId,
        _BookedPatients.concatenated_name,
        _BookedPatients.Age,
        _BookedPatients.book_cat,
        _Payer.CustomerName
       
}
