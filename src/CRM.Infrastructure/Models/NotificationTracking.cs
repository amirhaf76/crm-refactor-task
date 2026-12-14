using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace CRM.Infrastructure.Models
{
    public class NotificationTracking
    {
        [Key]
        public int Id { get; set; }
        
        [Required]
        public int CrmActivityId { get; set; }
        
        public string MessageId { get; set; } // Provider specific ID
        
        public string Status { get; set; } // e.g., "Pending", "Sent", "Failed"
        
        public DateTime? LastProcessedAt { get; set; }
        
        public string ErrorMessage { get; set; }

        [ForeignKey("CrmActivityId")]
        public virtual CrmActivity CrmActivity { get; set; }
    }
}
