using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Database
{
    public class PaymentCardIB220188
    {
        [Key]
        public int Id { get; set; }

        [Required]
        [MaxLength(12)]
        [MinLength(12)]
        public string CardNumber { get; set; } = string.Empty;

        public int UserId { get; set; }
        [ForeignKey("UserId")]
        public User? User { get; set; }

        public int CVC { get; set; }

        [Required]
        [Column(TypeName =
         "decimal(18,2)")]
        public decimal StartAmount { get; set; }
        public DateTime ValidUntil { get; set; }
    }
}
