using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Requests
{
    public class PaymentCardUpsertRequest
    {
        [Required]
        [MaxLength(12)]
        [MinLength(12)]
        public string CardNumber { get; set; } = string.Empty;

        public int UserId { get; set; }

        public int CVC { get; set; }

        public decimal StartAmount { get; set; }
        public DateTime ValidUntil { get; set; }
    }
}
