@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Inc Reporting Info'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define root view entity ZINCIDENT_C_REPORT
  provider contract transactional_query
  as projection on ZINCIDENT_I_REPORT
{
      //@Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      //@Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key UUID,
      @EndUserText.label: 'Date of Incident'
      IncidentDate,
      AdmId,
      /**    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
          @EndUserText.label: 'Incident'
          Incident,
          @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
          @EndUserText.label: 'Sentinel Event'
          SentinelEvent, **/
      @EndUserText.label: 'Time'
      Time,
      @EndUserText.label: 'Location'
      Location,
      @EndUserText.label: 'Department'
      Department,
      /**   @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
         @EndUserText.label: 'Staff'
         Staff,
         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
         @EndUserText.label: 'Inpatient'
         Inpatient,
         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
         @EndUserText.label: 'Outpatient'
         Outpatient,
         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
         @EndUserText.label: 'Visitors'
         Visitors,
         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
         @EndUserText.label: 'Outsource Staff'
         OutsourceStaff,
         @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
         @EndUserText.label: 'Others'
         Others, **/
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PERSON_INVOLVE', element: 'text' }, distinctValues: true}]
      @EndUserText.label: 'Person Involved'
      PersonInvolved,
      IsOthers,
      @EndUserText.label: 'Description'
      OthersText,
      @EndUserText.label: 'Patient Name'
      PatientName,
      @EndUserText.label: 'UHID No.'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },useForValidation: true}]
      Uhid,
      @EndUserText.label: 'Age'
      Age,
      @EndUserText.label: 'Sex'
      Sex,
      @EndUserText.label: 'Name'
      StaffName,
      @EndUserText.label: 'Designation'
      StaffDesg,
      @EndUserText.label: 'Department'
      StaffDep,
      @EndUserText.label: 'Employee ID'
      EmpID,
      @EndUserText.label: 'Serial Number'
      SerialNum,
      @EndUserText.label: 'Clinical Associated Incidents'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      ClinAssocInc,
      @EndUserText.label: 'Medication Incidents'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      MedInc,
      @EndUserText.label: 'Personal Accidents / Injuries'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      PersAccInj,
      @EndUserText.label: 'Security Incidents'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      SecInc,
      @EndUserText.label: 'Fire Incidents'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      FireInc,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      @EndUserText.label: 'Laboratory Incidents'
      LabInc,
      @EndUserText.label: 'Radiation Incidents'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      RadInc,
      @EndUserText.label: 'Equipment / Property'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      EquipProp,
      @EndUserText.label: 'Violence, Abuse & Harrasment Incidents'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      ViolenceAbuse,
      @EndUserText.label: 'Others'
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_APPROVED', element: 'text' }, distinctValues: true}]
      OthersInc,
      IsOthersIncDescrip,
      @EndUserText.label: 'Description'
      OthersIncDescrip,
      @EndUserText.label: 'Overview of Incident'
      OverviewInc,
      @EndUserText.label: 'Immediate Action Taken'
      ImmediateAction,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_MED_INTERVAL', element: 'text' }, distinctValues: true}]
      @EndUserText.label: 'Any Medical Intervention?'
      MedInterv,
      IsMedInterv,
      @EndUserText.label: 'If yes explain briefly'
      MedIntervExp,
      @EndUserText.label: 'Name'
      ReportName,
      @EndUserText.label: 'Department'
      ReportDept,
      @EndUserText.label: 'Name'
      InvolveName,
      @EndUserText.label: 'Department'
      InvolveDep,
      @EndUserText.label: 'Supervisor Comments'
      SuprCmnt,
      @EndUserText.label: 'Full Name'
      SuprName,
      @EndUserText.label: 'Designation'
      SuprDesig,
      @EndUserText.label: 'Date'
      SuprDate,
      @EndUserText.label: 'Time'
      SuprTime,
      @EndUserText.label: 'In Charge Comments'
      InchargeCmnt,
      @EndUserText.label: 'Full Name'
      InchargeName,
      @EndUserText.label: 'Designation'
      InchargeDesig,
      @EndUserText.label: 'Date'
      InchargeDate,
      @EndUserText.label: 'Time'
      InchargeTime,
      @EndUserText.label: 'Name'
      RepRecName,
      @EndUserText.label: 'Date'
      RepRecDate,
      @EndUserText.label: 'Time'
      RepRecTime,
      @EndUserText.label: 'Report Number'
      IncRepNum,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'Filename',
       contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged
}
