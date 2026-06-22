using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Responses
{
    public class CartResponse
    {
        public int Id { get; set; }

        public int UserId { get; set; }

        public string? SessionId { get; set; }

        public DateTime CreatedAt { get; set; }

        public DateTime? UpdatedAt { get; set; }

        public ICollection<CartItemResponse> CartItems { get; set; } = new List<CartItemResponse>();
    }
}
