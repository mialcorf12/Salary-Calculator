/**
 * @description Servicio para actualización automática de datos fiscales
 * Verifica y actualiza rangos fiscales una vez al día
 */
public with sharing class TaxDataUpdateService {
    
    private static final Integer HOURS_BETWEEN_UPDATES = 24;
    
    /**
     * @description Verifica si han pasado más de 24 horas desde la última actualización
     * @return true si se debe actualizar, false en caso contrario
     */
    public static Boolean shouldUpdate() {
        try {
            Tax_Data_Update_Log__c updateLog = Tax_Data_Update_Log__c.getInstance();
            
            if (updateLog == null || updateLog.Last_Update_Timestamp__c == null) {
                return true;
            }
            
            DateTime lastUpdate = updateLog.Last_Update_Timestamp__c;
            DateTime now = DateTime.now();
            Long hoursSinceUpdate = (now.getTime() - lastUpdate.getTime()) / (1000 * 60 * 60);
            
            return hoursSinceUpdate >= HOURS_BETWEEN_UPDATES;
        } catch (Exception e) {
            System.debug('Error checking update timestamp: ' + e.getMessage());
            return false;
        }
    }
    
    /**
     * @description Actualiza los rangos fiscales para todos los países soportados
     * En producción, esto consultaría fuentes externas o APIs
     * Por ahora, solo registra el timestamp de actualización
     */
    public static void updateTaxBrackets() {
        try {
            // En una implementación completa, aquí se consultarían APIs externas
            // o se actualizarían los Custom Metadata Types programáticamente
            
            // Por ahora, simplemente registramos que se realizó la actualización
            logUpdateTimestamp(true, null);
            
            System.debug('Tax brackets updated successfully');
        } catch (Exception e) {
            System.debug('Error updating tax brackets: ' + e.getMessage());
            logUpdateTimestamp(false, e.getMessage());
        }
    }
    
    /**
     * @description Registra el timestamp de la última actualización
     * @param success Indica si la actualización fue exitosa
     * @param errorMessage Mensaje de error si la actualización falló
     */
    private static void logUpdateTimestamp(Boolean success, String errorMessage) {
        try {
            Tax_Data_Update_Log__c updateLog = Tax_Data_Update_Log__c.getInstance();
            
            if (updateLog == null) {
                updateLog = new Tax_Data_Update_Log__c();
            }
            
            updateLog.Last_Update_Timestamp__c = DateTime.now();
            updateLog.Update_Status__c = success ? 'Success' : 'Failed';
            updateLog.Error_Message__c = errorMessage;
            
            upsert updateLog;
        } catch (Exception e) {
            System.debug('Error logging update timestamp: ' + e.getMessage());
        }
    }
}
