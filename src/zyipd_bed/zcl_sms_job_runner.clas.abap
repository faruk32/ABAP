CLASS zcl_sms_job_runner DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    " Use the modern Application Job interfaces matching your sample
    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
    inTERFACES IF_APJ_RT_RUN .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SMS_JOB_RUNNER IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
    " Leave empty as no selection screen parameters are needed
  ENDMETHOD.


  METHOD IF_APJ_RT_EXEC_OBJECT~EXECUTE.

  ENDMETHOD.


  METHOD IF_APJ_RT_RUN~EXECUTE.
    DATA: LO_SMS_SERVICE            TYPE REF TO ZCL_SMS_SERVICE,
          APPLICATION_LOG           TYPE REF TO IF_BALI_LOG,
          APPLICATION_LOG_FREE_TEXT TYPE REF TO IF_BALI_FREE_TEXT_SETTER.

    TRY.
        " 1. Execute your core SMS Queue processing logic
        LO_SMS_SERVICE = NEW ZCL_SMS_SERVICE( ).
        LO_SMS_SERVICE->PROCESS_QUEUE( ).

        " 2. Log Success to Fiori Application Logs
        APPLICATION_LOG = CL_BALI_LOG=>CREATE_WITH_HEADER(
                            HEADER = CL_BALI_HEADER_SETTER=>CREATE(
                                       OBJECT    = 'ZSMS_JOB' " Replace with your actual log object if you created one in ADT
                                       SUBOBJECT = 'PROCESS' ) ).

        APPLICATION_LOG_FREE_TEXT = CL_BALI_FREE_TEXT_SETTER=>CREATE(
                                        SEVERITY = IF_BALI_CONSTANTS=>C_SEVERITY_INFORMATION
                                        TEXT     = 'SMS Queue background processor executed successfully.' ).

        APPLICATION_LOG->ADD_ITEM( ITEM = APPLICATION_LOG_FREE_TEXT ).

        CL_BALI_LOG_DB=>GET_INSTANCE( )->SAVE_LOG(
            LOG                        = APPLICATION_LOG
            ASSIGN_TO_CURRENT_APPL_JOB = ABAP_TRUE ).

      CATCH CX_ROOT INTO DATA(LX_ERROR).
        " 3. Log Failures/Dumps to Fiori Application Logs
        TRY.
            APPLICATION_LOG = CL_BALI_LOG=>CREATE_WITH_HEADER(
                                HEADER = CL_BALI_HEADER_SETTER=>CREATE(
                                           OBJECT    = 'ZSMS_JOB'
                                           SUBOBJECT = 'PROCESS' ) ).

            APPLICATION_LOG_FREE_TEXT = CL_BALI_FREE_TEXT_SETTER=>CREATE(
                                            SEVERITY = IF_BALI_CONSTANTS=>C_SEVERITY_ERROR
                                            TEXT     = |Error processing SMS Queue: { LX_ERROR->GET_TEXT( ) }| ).

            APPLICATION_LOG->ADD_ITEM( ITEM = APPLICATION_LOG_FREE_TEXT ).

            CL_BALI_LOG_DB=>GET_INSTANCE( )->SAVE_LOG(
                LOG                        = APPLICATION_LOG
                ASSIGN_TO_CURRENT_APPL_JOB = ABAP_TRUE ).
          CATCH CX_ROOT.
            " Ignore logging framework errors to prevent secondary dumps
        ENDTRY.

        " 4. Re-raise the exception to turn the background job status RED in Fiori
*        RAISE EXCEPTION TYPE cx_apj_rt_exec_object
*          EXPORTING
*            previous = lx_error.

    ENDTRY.
  ENDMETHOD.
ENDCLASS.
